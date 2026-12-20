---
description: Reference for a model writing, reviewing, or maintaining Django applications - project layout, settings, models, migrations, ORM queries, transactions, views, templates, async, tasks, security, testing, and tooling
---

<!-- Load this file into context before writing, reviewing, or cleaning up Django code. Sections are consulted one at a time; their combined length is never the constraint count. -->

# Rulebook: Writing Django

This file equips a model to write, extend, review, and maintain Django applications. Read the non-negotiable rules and the closing restatement first; they bind every edit. Sections run from foundation to operations and are consulted one at a time, so the length of this file stays separate from the active constraint count. Terms hold one meaning throughout: "the project" is the repository root and configuration package, "an app" is one Django application registered in `INSTALLED_APPS`, "a model" is a `django.db.models.Model` subclass, "a queryset" is a lazy `QuerySet` chain, "a view" is a callable taking an `HttpRequest` and returning an `HttpResponse`, "a service" is a plain Python function coordinating domain writes and side effects, and "a task" is an out-of-band background job. Target Django 5.2 LTS and Django 6.0+ (including 6.1) on Python 3.12+.

![The Django Workshop](images/django-rulebook.jpg)

## Applying these rules to an existing codebase

- Match a settled local convention over the default here when the repository already fixes a choice (layout root, `pytest` versus `django.test.TestCase`, Django REST Framework versus Django Ninja, function-based versus class-based views).
- Encode modern Django 5.2+ and 6.0+ APIs on touched code (`STORAGES`, `CheckConstraint(condition=...)`, `db_default`, `format_html` with arguments), and name the replacement whenever you flag a deprecated construct.
- Flag destructive schema changes, custom user model swaps, and project-wide structural shifts to the human before editing files.
- When a rule requires detecting a project setting and the codebase is mixed or ambiguous, ask the human to pick between the concrete options rather than guessing.

## Non-negotiable rules

Follow these six rules on every change; they are restated at the end.

- Define a custom `User` model (`AUTH_USER_MODEL`) before the first migration in every greenfield project; in an already-migrated project using `auth.User`, keep `auth.User` and stop to ask the human before attempting a mid-stream swap (section 2).
- Enforce data invariants in the database with `Meta.constraints`, explicit `on_delete`, and transactions rather than relying on `Model.clean()` alone, because `Model.save()`, `QuerySet.update()`, and `bulk_create()` skip `full_clean()` (sections 2, 4).
- Ship column removals, column renames, and large-table indexes as expand-and-contract steps (`SeparateDatabaseAndState`, `AddIndexConcurrently` with `atomic = False`) so live workers keep running across rolling deploys (section 3).
- Scope every object lookup to the authenticated principal's queryset (`Model.objects.for_user(request.user)`) and preload traversed relations (`select_related`, `prefetch_related`), preventing IDOR leaks and N+1 query loops together (sections 4, 8).
- Defer external HTTP calls, emails, and background task enqueueing to `transaction.on_commit()` with primitive primary keys, keeping database transactions short and lock-free (sections 4, 7).
- Gate every change with `ruff check`, `mypy`, `manage.py check --deploy`, `manage.py makemigrations --check --dry-run`, and the test suite before committing (sections 9, 10).

---

## 1. Project layout, apps, and settings

### 1.1 Repository and app structure

Initialize the project package at the repository root as `config/` (`uv run django-admin startproject config .`) so `manage.py` sits beside `pyproject.toml` and imports use a uniform `config.settings` and `config.asgi:application` path ([Applications reference](https://docs.djangoproject.com/en/stable/ref/applications/)).

```
myproject/
  pyproject.toml          # dependencies, ruff, mypy, pytest, djlint config
  uv.lock                 # committed cross-platform lockfile
  manage.py
  config/
    __init__.py
    settings.py           # single Twelve-Factor settings module
    urls.py
    asgi.py
    wsgi.py
  accounts/               # custom User model and auth flows
  billing/                # cohesive bounded domain app
    migrations/
    models.py
    querysets.py
    services.py
    views.py
    urls.py
    tests/
  templates/
  static/
```

- Group apps around cohesive bounded domains (`accounts`, `catalog`, `billing`), keeping 1 app per domain rather than 1 app per model; premature micro-apps trigger `CircularDependencyError` in migrations and scatter transactional logic.
- Split a growing module inside an existing app into a subpackage (`billing/models/`, re-exporting every model in `billing/models/__init__.py`) before creating a new app.
- Place apps either flat at the repository root (`billing/`) or inside a real Python package (`myproject/billing/` with `__init__.py`), and avoid mutating `sys.path` with `sys.path.insert(0, "apps")`, which causes dual-import identity bugs (`apps.billing.models.Invoice is not billing.models.Invoice`).
- When nesting apps inside `myproject/`, set `name = "myproject.billing"` and `label = "billing"` on `AppConfig` so table prefixes and migration names stay short and stable.
- Manage dependencies in `pyproject.toml` with `uv` (`[tool.uv] package = false` for non-distributed web apps), put dev/test tools under `[dependency-groups]`, and commit `uv.lock`.

### 1.2 `AppConfig` and startup discipline

`AppConfig.ready()` executes on every management command (`collectstatic`, `makemigrations`, `check`, `test`), not only under a web server ([`AppConfig.ready()` docs](https://docs.djangoproject.com/en/stable/ref/applications/#django.apps.AppConfig.ready)).

- Keep `<app>/__init__.py` empty and `<app>/apps.py` free of module-level model imports; importing models before the app registry populates raises `AppRegistryNotReady`.
- Omit database queries and network calls from `AppConfig.ready()`; boot-time queries hit the configured database before `pytest` or `manage.py test` switches to the test database, break offline image builds, and trigger `RuntimeWarning` on Django 5.0+.
- Register `@register()` system checks in `ready()` for startup invariants so validation runs during `manage.py check --deploy` without slowing worker boot ([System check framework](https://docs.djangoproject.com/en/stable/topics/checks/)).
- Declare `default_auto_field = "django.db.models.BigAutoField"` explicitly on every reusable app shipping migrations so consumer overrides do not generate spurious migrations (Django 6.0 defaults `DEFAULT_AUTO_FIELD` to `BigAutoField` for projects).

```python
# bad - module-level model import crashes Stage 1; DB query in ready() runs during collectstatic
from django.apps import AppConfig
from .models import Plan

class BillingConfig(AppConfig):
    name = "billing"

    def ready(self) -> None:
        if not Plan.objects.exists():
            Plan.objects.create(slug="free")

# good - clean module scope; ready() registers static/deploy checks only
from django.apps import AppConfig

class BillingConfig(AppConfig):
    name = "billing"
    default_auto_field = "django.db.models.BigAutoField"

    def ready(self) -> None:
        from . import checks  # noqa: F401
```

### 1.3 Twelve-Factor settings, `STORAGES`, and connection pooling

- Keep one `config/settings.py` file reading environment variables through typed readers (`django-environ`, `pydantic-settings`, or explicit helper functions) instead of `settings/prod.py` files with `from .base import *`; star-imports break static analysis and freeze derived values calculated in `base.py` before downstream overrides run ([Settings docs](https://docs.djangoproject.com/en/stable/topics/settings/)).
- Import settings exclusively via `from django.conf import settings`, and treat `settings` as immutable at runtime (override in tests with `override_settings` or pytest's `settings` fixture).
- Define both `"default"` and `"staticfiles"` keys whenever declaring `STORAGES` (which replaced `DEFAULT_FILE_STORAGE` and `STATICFILES_STORAGE` in Django 4.2/5.1), because Django replaces the entire `STORAGES` dictionary rather than merging keys ([`STORAGES` docs](https://docs.djangoproject.com/en/stable/ref/settings/#std-setting-STORAGES)).
- Pick exactly one database connection reuse strategy ([PostgreSQL connection pool docs](https://docs.djangoproject.com/en/stable/ref/databases/#connection-pool)):
  - **In-process pooling (Django 5.1+, WSGI or ASGI):** install `psycopg[pool]`, set `OPTIONS["pool"]` (`min_size`, `max_size`, `timeout`, `max_lifetime`), and keep `CONN_MAX_AGE = 0` so connections return to the pool at the end of each request.
  - **Persistent per-thread connections (WSGI only):** set `CONN_MAX_AGE = 60` (below your firewall/DB idle timeout) paired with `CONN_HEALTH_CHECKS = True`, and omit `OPTIONS["pool"]`. Under ASGI, always set `CONN_MAX_AGE = 0` to prevent coroutine connection leaks.
  - **External transaction pooler (PgBouncer):** set `CONN_MAX_AGE = 0` (or match pooler lifetime), set `DISABLE_SERVER_SIDE_CURSORS = True`, and set `OPTIONS["prepare_threshold"] = None` if transaction-mode pooling shares backend sessions across clients.
- Configure `CACHES["default"]` with `django.core.cache.backends.redis.RedisCache` (or `PyMemcacheCache`) in multi-worker deployments; the default `LocMemCache` isolates state per worker process.
- Include `"disable_existing_loggers": False` in every custom `LOGGING` dictionary; Python's `dictConfig` defaults that key to `True`, which silences `django.security` and `django.request` error logs.

```python
# config/settings.py (Django 5.2+ / 6.0+)
from pathlib import Path
import environ

BASE_DIR = Path(__file__).resolve().parent.parent
env = environ.Env(DEBUG=(bool, False))

DEBUG = env("DEBUG")
SECRET_KEY = env("SECRET_KEY")
ALLOWED_HOSTS = env.list("ALLOWED_HOSTS", default=["localhost", "127.0.0.1"] if DEBUG else [])

DATABASES = {
    "default": {
        **env.db("DATABASE_URL"),
        "CONN_MAX_AGE": 0,  # 0 returns connections to psycopg_pool after each request
        "CONN_HEALTH_CHECKS": True,
        "OPTIONS": {
            "connect_timeout": 3,
            "pool": {"min_size": 2, "max_size": 16, "timeout": 5.0, "max_lifetime": 1800},
            "options": "-c statement_timeout=5000 -c lock_timeout=2000 -c idle_in_transaction_session_timeout=15000",
        },
    }
}

STORAGES = {
    "default": {"BACKEND": "django.core.files.storage.FileSystemStorage"},
    "staticfiles": {"BACKEND": "whitenoise.storage.CompressedManifestStaticFilesStorage"},
}
```

### Corrections

- `from .base import *` in `settings/production.py` -> single `config/settings.py` reading typed environment variables - star-imports hide undefined names and miscompute derived settings.
- `STATICFILES_STORAGE = "..."` or `DEFAULT_FILE_STORAGE = "..."` -> `STORAGES = {"default": {...}, "staticfiles": {...}}` - the legacy settings were removed in Django 5.1.
- `STORAGES = {"staticfiles": {...}}` omitting `"default"` -> include both `"default"` and `"staticfiles"` - Django overwrites the whole dict.
- `CONN_MAX_AGE = 600` alongside `OPTIONS = {"pool": True}` -> set `CONN_MAX_AGE = 0` when `pool` is enabled - `CONN_MAX_AGE = 0` is what releases connections back into `psycopg_pool`.
- `LOGGING = {"version": 1, "handlers": ...}` missing `disable_existing_loggers` -> add `"disable_existing_loggers": False` - keeps `django.security` and `django.request` active.

---

## 2. Models, fields, and constraints

### 2.1 Custom `User` model and primary keys

- Create a custom `User(AbstractUser)` model in an `accounts` or `users` app and set `AUTH_USER_MODEL = "accounts.User"` before generating `0001_initial` on every new project ([Customizing authentication](https://docs.djangoproject.com/en/stable/topics/auth/customizing/#substituting-a-custom-user-model)).
- Reference the user model with `settings.AUTH_USER_MODEL` on `ForeignKey`/`ManyToManyField` declarations and `get_user_model()` at runtime, rather than importing `User` directly across apps.
- Escape hatch: if an existing codebase already ran migrations against `auth.User`, keep `auth.User` and attach profile fields via `OneToOneField` unless the human explicitly approves a multi-step `db_table` migration plan.
- Use `BigAutoField` for internal primary keys paired with an indexed `public_id = models.UUIDField(default=uuid.uuid7, unique=True, editable=False)` (or a `SlugField`) for URLs and APIs: 8-byte bigint keys keep B-tree indexes and foreign keys compact while `public_id` hides sequential counts ([Bullet Proofing Django Models](https://hakibenita.com/bullet-proofing-django-models)).
- When a single `UUIDField(primary_key=True)` is required, generate time-ordered UUIDv7 (`uuid.uuid7` on Python 3.14+, `uuid6.uuid7` on Python 3.12-3.13, or `db_default=UUID7()` on Django 6.1+ with PostgreSQL 18+) instead of random `uuid.uuid4`, which scatters inserts across B-tree pages and bloats WAL volume.
- Restrict `models.CompositePrimaryKey` (Django 5.2+) to leaf join tables or partitioned tables that are neither registered in Django Admin nor targeted by a `ForeignKey`, because Django forbids `ForeignKey` references to composite-PK models ([Composite primary keys](https://docs.djangoproject.com/en/stable/topics/composite-primary-key/)).

### 2.2 Field definitions and defaults

- Omit `null=True` on text-based fields (`CharField`, `TextField`, `EmailField`, `SlugField`, `URLField`) and use `blank=True, default=""` so empty text has one database representation (`""`) instead of both `NULL` and `""` (Ruff `DJ001`; [`Field.null` docs](https://docs.djangoproject.com/en/stable/ref/models/fields/#null)).
- For an optional unique text column (such as an optional coupon code or external SKU), keep `blank=True, default=""` without `null=True` and add a partial `UniqueConstraint(fields=["sku"], condition=~Q(sku=""), name=...)`.
- Define closed value sets with `models.TextChoices` or `models.IntegerChoices`, pass the enum class directly (`choices=Status`, supported in Django 5.0+), and back it with a `CheckConstraint` so raw SQL and `QuerySet.update()` enforce the same set as forms.
- Pass uninvoked callables (`default=dict`, `default=list`, `default=timezone.now`) rather than mutable literals or called results (`default=timezone.now()` freezes import time), and pair Python `default` with SQL `db_default` (Django 5.0+) so non-ORM writers and rolling deploys share one default ([`Field.db_default` docs](https://docs.djangoproject.com/en/stable/ref/models/fields/#db-default)).
- Prefer `created_at = models.DateTimeField(default=timezone.now, db_default=Now())` over `auto_now_add=True`, which forces `editable=False` and blocks explicit timestamps in backfills and tests. Remember `QuerySet.update()` skips `auto_now=True`; pass `updated_at=Now()` on bulk updates.
- State `on_delete` and `related_name` explicitly on every `ForeignKey`: default to `models.PROTECT` for business records so accidental parent deletion raises `ProtectedError` instead of wiping history, use `related_name="+"` when reverse traversal is unneeded, and use Django 6.1's `models.DB_CASCADE` / `DB_SET_NULL` only when high-volume SQL-level deletes should deliberately skip Python delete signals.
- Set `db_index=False` on a `ForeignKey` when that column already appears first in a composite `Meta.indexes` or `UniqueConstraint` entry, avoiding duplicate single-column B-tree maintenance.
- Use `models.GeneratedField` (Django 5.0+; refreshed automatically via `RETURNING` on `save()` in 6.0+) only for deterministic expressions over columns on the same row.

### 2.3 Database constraints, indexes, and model layout

`Model.save()`, `objects.create()`, `bulk_create()`, and `QuerySet.update()` do not call `full_clean()` ([Validating objects](https://docs.djangoproject.com/en/stable/ref/models/instances/#validating-objects)). Since Django 4.1, `full_clean()` also evaluates `Meta.constraints`, so declaring rules in `Meta.constraints` gives both friendly form validation errors and database-level enforcement.

- Replace `Meta.unique_together` and `Meta.index_together` (removed in 5.1) with `UniqueConstraint` and `models.Index` inside `Meta.constraints` and `Meta.indexes`.
- Pass keyword arguments `condition=Q(...)` and `name="..."` to `CheckConstraint` and `UniqueConstraint`; positional arguments and `CheckConstraint(check=...)` were deprecated in 5.0/5.1 and removed in Django 6.0 ([Constraints reference](https://docs.djangoproject.com/en/stable/ref/models/constraints/)).
- Design indexes to match actual `WHERE` and `ORDER BY` clauses: place equality columns before range or sort columns in B-tree `Index(fields=[...])`, add `include=[...]` for index-only scans, add `condition=Q(...)` for skewed partial subsets, and use PostgreSQL `GinIndex` for `JSONField` containment or trigram search.
- Order model bodies consistently (Ruff `DJ008`, `DJ012`): choice enums -> fields -> custom manager (`objects`) -> `class Meta` -> `__str__` -> `save` -> `get_absolute_url` -> domain methods. Return a plain already-loaded string attribute (or ID) from `__str__`, never an unfetched `ForeignKey` attribute that fires hidden N+1 queries in Django Admin and logs.

```python
# bad - UUIDv4 PK, null=True CharField, tuple choices, auto_now_add, legacy check= (TypeError in 6.0)
class BadCoupon(models.Model):
    id = models.UUIDField(primary_key=True, default=uuid.uuid4)
    code = models.CharField(max_length=32, null=True, blank=True, unique=True)
    status = models.CharField(max_length=16, choices=(("active", "Active"), ("expired", "Expired")))
    meta = models.JSONField(default={})
    created_at = models.DateTimeField(auto_now_add=True)
    created_by = models.ForeignKey("accounts.User", on_delete=models.CASCADE)

    class Meta:
        unique_together = [("code", "status")]
        constraints = [models.CheckConstraint(check=Q(discount_pct__lte=100), name="pct_lte_100")]

# good - BigAutoField + UUIDv7, blank=True default="", TextChoices + CheckConstraint(condition=...)
import uuid
from django.conf import settings
from django.db import models
from django.db.models import F, Q
from django.db.models.functions import Lower, Now
from django.utils import timezone

class Coupon(models.Model):
    class Status(models.TextChoices):
        ACTIVE = "active", "Active"
        EXPIRED = "expired", "Expired"

    id = models.BigAutoField(primary_key=True)
    public_id = models.UUIDField(default=uuid.uuid7, unique=True, editable=False)
    code = models.CharField(max_length=32, blank=True, default="")
    status = models.CharField(max_length=16, choices=Status, default=Status.ACTIVE, db_default=Status.ACTIVE)
    discount_pct = models.PositiveSmallIntegerField()
    starts_at = models.DateTimeField()
    ends_at = models.DateTimeField()
    meta = models.JSONField(default=dict)
    created_at = models.DateTimeField(default=timezone.now, db_default=Now())
    created_by = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT, related_name="+")

    class Meta:
        constraints = [
            models.UniqueConstraint(
                Lower("code"),
                condition=~Q(code=""),
                name="%(app_label)s_%(class)s_code_ci_uniq",
            ),
            models.CheckConstraint(
                condition=Q(status__in=["active", "expired"]),
                name="%(app_label)s_%(class)s_status_valid",
            ),
            models.CheckConstraint(
                condition=Q(discount_pct__gte=1, discount_pct__lte=100) & Q(ends_at__gt=F("starts_at")),
                name="%(app_label)s_%(class)s_pct_and_window_valid",
            ),
        ]
        indexes = [
            models.Index(
                fields=["ends_at"],
                include=["discount_pct"],
                condition=Q(status="active"),
                name="coupon_active_ends_cov_idx",
            ),
        ]

    def __str__(self) -> str:
        return self.code or str(self.public_id)
```

### Corrections

- `CharField(..., null=True, blank=True)` -> `CharField(..., blank=True, default="")` - eliminates dual `NULL` and `""` empty states (`DJ001`).
- `CheckConstraint(check=Q(...), name="...")` -> `CheckConstraint(condition=Q(...), name="...")` - `check=` was removed in Django 6.0.
- `UUIDField(primary_key=True, default=uuid.uuid4)` -> `BigAutoField` PK + `UUIDField(default=uuid.uuid7, unique=True)` (or `uuid.uuid7` PK) - avoids random B-tree page splits.
- `JSONField(default={})` or `DateTimeField(default=timezone.now())` -> `default=dict` and `default=timezone.now` - evaluates per instance instead of sharing or freezing import time.
- `def __str__(self): return f"{self.user.email}"` -> return `f"Order {self.pk} (user {self.user_id})"` - reading `self.user.email` triggers hidden SQL queries in Admin changelists and error pages.

---

## 3. Zero-downtime migrations

Django's ORM lists every model column explicitly in `SELECT` statements. Dropping or renaming a column in the same deployment that removes it from Python code crashes live previous-release workers with `UndefinedColumn` while the rollout is in flight.

### 3.1 Expand-and-contract schema changes

- Remove a column across two separate releases using `SeparateDatabaseAndState` ([`SeparateDatabaseAndState` docs](https://docs.djangoproject.com/en/stable/ref/migration-operations/#separatedatabaseandstate)):
  1. **Release 1 (state removal):** delete the field from `models.py` and wrap `RemoveField` inside `state_operations=[...]`, pairing `database_operations=[...]` with `ALTER COLUMN ... DROP NOT NULL` (or a `db_default`) so live old workers can still read and insert rows while new workers ignore the column.
  2. **Release 2 (physical drop):** once zero Release 1 workers remain running, ship a migration running `ALTER TABLE ... DROP COLUMN` inside `database_operations` (or `RemoveField` if deferred).
- Rename a column across three steps rather than `RenameField`: add the new nullable/defaulted column and dual-write both columns, backfill existing rows in batches and switch reads to the new column, then drop the old column via the two-release removal sequence above.
- Supply `db_default` whenever adding a `NOT NULL` column to an existing table; plain Python `default=` drops the SQL `DEFAULT` clause at the end of `AddField`, causing old workers during a rolling deploy to fail with `NotNullViolation` on `INSERT`.

### 3.2 Non-blocking PostgreSQL indexes and constraints

- Build and drop indexes on populated PostgreSQL tables in a dedicated migration file with `atomic = False` using `AddIndexConcurrently` and `RemoveIndexConcurrently` from `django.contrib.postgres.operations`; standard `AddIndex` acquires a `SHARE` lock that blocks writes for the duration of the scan ([PostgreSQL migration operations](https://docs.djangoproject.com/en/stable/ref/contrib/postgres/operations/#addindexconcurrently)).
- Isolate each concurrent index operation from schema-altering DDL in the same file so a failed concurrent build is easy to clean up and re-run without leaving partial DDL committed.
- Add check or foreign-key constraints to large PostgreSQL tables in two steps: `AddConstraintNotValid` first (instant metadata catalog update validating new writes only), followed by `ValidateConstraint` in a subsequent migration (acquires `SHARE UPDATE EXCLUSIVE`, allowing concurrent reads and writes).

### 3.3 Safe data migrations and linear history

- Resolve models inside `RunPython` functions via `apps.get_model("app_label", "ModelName")` and route queries through `using(schema_editor.connection.alias)`; importing a live model class directly breaks historical migrations as soon as later commits remove or rename a field on `models.py` ([Data migrations](https://docs.djangoproject.com/en/stable/topics/migrations/#data-migrations)).
- Pass an explicit `reverse_code` function (or `migrations.RunPython.noop` when reversal is intentionally a no-op) to every `RunPython` operation so rollbacks remain executable, and set `elidable = True` on pure backfill operations so future `squashmigrations` runs can prune them.
- Batch large data backfills by primary-key range (`filter(pk__gt=last_pk).order_by("pk")[:2000]`) inside a migration with `atomic = False` and per-batch `with transaction.atomic(using=db):` blocks so row locks release every few milliseconds instead of holding one giant transaction across millions of rows.
- Gate CI with `python manage.py makemigrations --check --dry-run` to reject uncommitted model drift, and adopt [`django-linear-migrations`](https://github.com/adamchainz/django-linear-migrations) so concurrent feature branches fail fast in CI instead of silently creating merge migrations.

```python
# bad - drops column while v1 pods still SELECT it, locks table with AddIndex, imports live model
from billing.models import Coupon

def backfill_bad(apps, schema_editor):
    for coupon in Coupon.objects.all():
        coupon.code = coupon.code.strip()
        coupon.save()

class BadMigration(migrations.Migration):
    operations = [
        migrations.RemoveField(model_name="coupon", name="legacy_tag"),
        migrations.AddIndex(model_name="coupon", index=models.Index(fields=["created_at"], name="cpn_created_idx")),
        migrations.RunPython(backfill_bad),
    ]

# good (Migration 1) - removes field from ORM state and drops NOT NULL so v1 pods survive rollout
from django.db import migrations

class Migration(migrations.Migration):
    dependencies = [("billing", "0010_previous")]
    operations = [
        migrations.SeparateDatabaseAndState(
            state_operations=[migrations.RemoveField(model_name="coupon", name="legacy_tag")],
            database_operations=[
                migrations.RunSQL(
                    sql='ALTER TABLE "billing_coupon" ALTER COLUMN "legacy_tag" DROP NOT NULL;',
                    reverse_sql='ALTER TABLE "billing_coupon" ALTER COLUMN "legacy_tag" SET NOT NULL;',
                ),
            ],
        ),
    ]

# good (Migration 2) - non-atomic concurrent index + keyset-batched historical RunPython
from django.contrib.postgres.operations import AddIndexConcurrently
from django.db import migrations, models, transaction
from django.db.models.functions import Trim

def trim_codes(apps, schema_editor) -> None:
    Coupon = apps.get_model("billing", "Coupon")
    db = schema_editor.connection.alias
    last_pk = 0
    while True:
        pks = list(Coupon.objects.using(db).filter(pk__gt=last_pk).order_by("pk").values_list("pk", flat=True)[:2000])
        if not pks:
            break
        with transaction.atomic(using=db):
            Coupon.objects.using(db).filter(pk__in=pks).update(code=Trim("code"))
        last_pk = pks[-1]

class Migration(migrations.Migration):
    atomic = False
    dependencies = [("billing", "0011_remove_legacy_tag_state")]
    operations = [
        AddIndexConcurrently(
            model_name="coupon",
            index=models.Index(fields=["created_at"], name="cpn_created_idx"),
        ),
        migrations.RunPython(trim_codes, reverse_code=migrations.RunPython.noop, elidable=True),
    ]
```

### Corrections

- `migrations.RemoveField(...)` in one deploy on a live table -> two-release `SeparateDatabaseAndState` removal - keeps rolling pods alive.
- `migrations.AddIndex(...)` on PostgreSQL -> `AddIndexConcurrently(...)` in a dedicated `atomic = False` migration - avoids write-blocking `SHARE` locks.
- `from myapp.models import Order` inside `migrations/*.py` -> `Order = apps.get_model("myapp", "Order")` - isolates historical schema from current `models.py`.
- `migrations.RunPython(fn)` omitting `reverse_code` -> `migrations.RunPython(fn, reverse_code=migrations.RunPython.noop)` - keeps migrations reversible.

---

## 4. ORM queries, transactions, and locking

### 4.1 Eager loading, projections, and existence checks

- Pass explicit relation names to `select_related("customer", "customer__plan")` for single-valued joins (forward `ForeignKey` and `OneToOneField`); bare `select_related()` with zero arguments joins unbounded graphs and is deprecated in Django 6.1 ([`select_related` docs](https://docs.djangoproject.com/en/stable/ref/models/querysets/#select-related)).
- Use `prefetch_related()` for `ManyToManyField`, reverse `ForeignKey`, and `GenericRelation` traversals, and wrap filtered or ordered prefetches in `Prefetch("items", queryset=Item.objects.filter(is_active=True).select_related("product"), to_attr="active_items")`; calling `order.items.filter(...)` or `.count()` inside a loop bypasses the prefetch cache and issues 1 extra query per parent row.
- Read foreign-key column values directly as `order.customer_id` rather than `order.customer.id`, avoiding an unnecessary join or lazy lookup.
- On Django 6.1+, opt hot paths into `QuerySet.fetch_mode(models.FETCH_PEERS)` to batch peer lazy loads automatically or `fetch_mode(models.FETCH_RAISE)` in tests/endpoints to fail fast on unexpected lazy queries ([Fetch modes](https://docs.djangoproject.com/en/6.1/topics/db/fetch-modes/)).
- Prefer `.values(...)` or `.values_list("id", "title", named=True)` (and `.values_list("pk", flat=True)` for single columns) over `.only()` and `.defer()` for read-only projections; accessing any deferred column later triggers 1 synchronous SQL query per row and raises `SynchronousOnlyOperation` inside `async def`.
- Match existence and length checks to queryset materialization:
  - When iterating rows anyway, evaluate once (`orders = list(qs)` or `if qs:` followed by `for o in qs:`) so `_result_cache` serves both the check and the loop in 1 query.
  - When rows are not iterated, call `qs.exists()`, `qs.contains(obj)`, or `qs.count()` so the database returns a scalar instead of hydrating model objects.
  - Inside outer queries, filter with `Exists(Subquery)` (`Order.objects.filter(Exists(LineItem.objects.filter(order=OuterRef("pk"))))`), which stops scanning at the first matching child row ([`Exists` docs](https://docs.djangoproject.com/en/stable/ref/models/expressions/#exists-subqueries)).

### 4.2 Atomic SQL updates, safe aggregation, and bulk writes

- Replace Python read-modify-write increments (`account.balance += delta; account.save()`) with atomic SQL expressions (`Account.objects.filter(pk=pk).update(balance=F("balance") + delta)`) to prevent lost updates under concurrency. On `instance.save()`, Django 5.2 LTS leaves `F()` objects assigned to the attribute until `instance.refresh_from_db()` runs, while Django 6.0+ refreshes `F()` values automatically via `RETURNING` on PostgreSQL, SQLite, and Oracle.
- Supply `default=0` (or `Decimal("0.00")`) on `Sum`, `Avg`, `Min`, and `Max`, or wrap subqueries in `Coalesce(Subquery(...), Value(0))`, because SQL aggregates over zero rows return `None`.
- Isolate aggregates across multiple multivalued relations into correlated `Subquery` annotations (`.order_by().values("order").annotate(total=Sum("amount")).values("total")`); combining `annotate(paid=Sum("payments__amount"), items=Count("items"))` in one query joins the tables into a Cartesian product and inflates `Sum` ([Combining multiple aggregations](https://docs.djangoproject.com/en/stable/topics/db/aggregation/#combining-multiple-aggregations)).
- Stream large querysets with `qs.iterator(chunk_size=2000)`; always pass `chunk_size` explicitly, because calling `.prefetch_related(...).iterator()` without `chunk_size` raises `ValueError` in Django 5.0+.
- Chunk iterables with `itertools.islice` before calling `bulk_create(batch, batch_size=1000)` or `bulk_update(batch, fields=[...], batch_size=1000)` so memory stays bounded, and pass `updated_at=Now()` explicitly whenever calling `QuerySet.update()` or `bulk_update()` on models with `auto_now=True`.

### 4.3 Transactions, savepoints, `on_commit`, and row locks

- Keep `with transaction.atomic():` blocks narrow and restricted to database reads and writes; perform HTTP requests, file uploads, and template rendering outside the transaction so connections and row locks return immediately ([Transactions docs](https://docs.djangoproject.com/en/stable/topics/db/transactions/)).
- Wrap any query whose `IntegrityError` or `DatabaseError` you catch inside its own inner `with transaction.atomic():` savepoint; catching a database exception directly inside an outer `atomic()` block leaves the PostgreSQL transaction aborted and raises `TransactionManagementError` on the next query.
- Schedule background tasks, webhooks, emails, and cache invalidations via `transaction.on_commit(functools.partial(fn, ...))` rather than invoking them mid-transaction or capturing loop variables in a late-binding `lambda`; mid-transaction tasks race ahead of `COMMIT` (`DoesNotExist`) and still fire if the transaction rolls back.
- Lock contended rows inside `transaction.atomic()` using deterministic primary-key order (`.order_by("pk")`) and `select_for_update(of=("self",), no_key=True)` on PostgreSQL: `of=("self",)` avoids locking joined lookup tables and prevents `NotSupportedError` on nullable `LEFT OUTER JOIN`s, `no_key=True` (`FOR NO KEY UPDATE`) allows concurrent child `ForeignKey` inserts, and ascending PK order prevents deadlocks.

```python
# bad - dual-join Sum inflation, caught IntegrityError poisons outer tx, mid-tx task race + loop lambda bug
with transaction.atomic():
    orders = Order.objects.annotate(paid=Sum("payments__amount"), cnt=Count("items"))
    try:
        CouponRedemption.objects.create(user=user, code=code)
    except IntegrityError:
        pass
    for order in orders:
        order.status = "paid"
        order.save(update_fields=["status"])
        send_receipt.enqueue(order_id=order.pk)
        transaction.on_commit(lambda: cache.delete(f"order:{order.pk}"))

# good - Subquery + Coalesce, inner savepoint for IntegrityError, partial() on_commit, scoped row lock
from decimal import Decimal
from functools import partial
from django.core.cache import cache
from django.db import IntegrityError, transaction
from django.db.models import OuterRef, Subquery, Sum, Value
from django.db.models.functions import Coalesce

paid_sq = (
    Payment.objects.filter(order=OuterRef("pk"))
    .order_by()
    .values("order")
    .annotate(total=Sum("amount"))
    .values("total")
)

with transaction.atomic():
    try:
        with transaction.atomic():
            CouponRedemption.objects.create(user=user, code=code)
    except IntegrityError:
        pass

    locked_orders = list(
        Order.objects.filter(pk__in=order_ids)
        .annotate(paid=Coalesce(Subquery(paid_sq), Value(Decimal("0.00"))))
        .order_by("pk")
        .select_for_update(of=("self",), no_key=True)
    )
    for order in locked_orders:
        order.status = Order.Status.PAID
        order.save(update_fields=["status"])
        transaction.on_commit(partial(send_receipt.enqueue, order_id=order.pk))
        transaction.on_commit(partial(cache.delete, f"order:{order.pk}"), robust=True)
```

### Corrections

- `order.items.filter(active=True)` inside a Python or template loop -> `Prefetch("items", queryset=Item.objects.filter(active=True), to_attr="active_items")` - avoids N+1 cache misses.
- `qs.prefetch_related("tags").iterator()` -> `qs.prefetch_related("tags").iterator(chunk_size=2000)` - omitting `chunk_size` raises `ValueError`.
- `except IntegrityError:` directly inside `with transaction.atomic():` -> nest the risky statement inside an inner `with transaction.atomic():` savepoint - keeps the outer transaction usable.
- `Account.objects.select_related("nullable_branch").select_for_update()` -> `.select_for_update(of=("self",), no_key=True)` - prevents PostgreSQL `FOR UPDATE cannot be applied to the nullable side of an outer join`.
- `transaction.on_commit(lambda: notify(item.pk))` inside a `for item in items:` loop -> `transaction.on_commit(partial(notify, item.pk))` - binds the current iteration's `pk` eagerly.

---

## 5. Business logic, views, and URLs

### 5.1 Placing domain logic and avoiding signals

- Keep views thin: parse HTTP inputs, check permissions, delegate to domain logic, and return an `HttpResponse` ([Django Views - The Right Way](https://spookylukey.github.io/django-views-the-right-way/thin-views.html)).
- Put composable read filters and authorization scopes on custom `QuerySet` classes exposed via `objects = OrderQuerySet.as_manager()` so callers chain `Order.objects.for_user(request.user).paid()` lazily in 1 SQL query ([Custom managers](https://docs.djangoproject.com/en/stable/topics/db/managers/#calling-custom-queryset-methods-from-the-manager)).
- Put multi-model writes, state transitions, and external side-effect orchestration into explicit keyword-only service functions (in `services.py`) or explicit model methods rather than scattering `Model.save()` hooks across views and serializers ([HackSoft Django Styleguide](https://github.com/HackSoftware/Django-Styleguide#services)).
- Avoid `pre_save`, `post_save`, and `m2m_changed` signals for intra-project business workflows: signals hide side effects from callers, complicate tracebacks, and are skipped completely by `QuerySet.update()`, `bulk_create()`, `bulk_update()`, and `models.DB_CASCADE` ([Signals docs](https://docs.djangoproject.com/en/stable/topics/signals/)). Reserve signals for decoupling reusable third-party packages whose models you do not control.

```python
# bad - post_save signal skipped on .update(), runs before COMMIT, and hides external API call
@receiver(post_save, sender=Order)
def ship_when_paid(sender, instance: Order, **kwargs) -> None:
    if instance.status == Order.Status.PAID:
        warehouse_client.ship(instance.pk)

# good - composable QuerySet scope + explicit transactional service scheduling post-commit task
class OrderQuerySet(models.QuerySet["Order"]):
    def for_user(self, user) -> Self:
        return self if user.is_staff else self.filter(buyer=user)

    def paid(self) -> Self:
        return self.filter(status=Order.Status.PAID)

@transaction.atomic
def order_mark_paid(*, order_id: int, actor) -> Order:
    order = Order.objects.select_for_update(of=("self",), no_key=True).get(pk=order_id)
    order.status = Order.Status.PAID
    order.save(update_fields=["status"])
    AuditEntry.objects.create(actor=actor, action="order.paid", target_id=order.pk)
    transaction.on_commit(partial(enqueue_shipment.enqueue, order_id=order.pk))
    return order
```

### 5.2 Views, HTTP verbs, authentication, and URLs

- Default to function-based views (FBVs); FBVs make URL parameters, HTTP method branching, and decorator order explicit in plain Python without multi-class MRO lookup puzzles ([The Pattern](https://spookylukey.github.io/django-views-the-right-way/the-pattern.html)).
- When a codebase uses class-based views (CBVs), keep custom inheritance depth to at most 1 project base class, place authentication mixins leftmost (`class InvoiceDetailView(LoginRequiredMixin, DetailView)`), avoid stacking multiple `UserPassesTestMixin` bases (Python MRO drops overridden `test_func` methods), and scope row visibility inside `get_queryset()` rather than `get_object()`.
- Restrict allowed HTTP verbs on every FBV with `@require_safe` (`GET` and `HEAD`), `@require_GET`, `@require_POST`, or `@require_http_methods([...])` so unsupported verbs return `405 Method Not Allowed` ([View decorators](https://docs.djangoproject.com/en/stable/topics/http/decorators/)). Perform state mutations exclusively on `POST`, `PUT`, `PATCH`, or `DELETE`, including logout (`LogoutView` requires `POST` in Django 5.0+).
- Enable `django.contrib.auth.middleware.LoginRequiredMiddleware` (Django 5.1+) after `AuthenticationMiddleware` so new views require login by default, and mark public routes, health checks, and webhooks explicitly with `@login_not_required` ([`LoginRequiredMiddleware` docs](https://docs.djangoproject.com/en/stable/ref/middleware/#django.contrib.auth.middleware.LoginRequiredMiddleware)).
- Declare `app_name = "<app>"` in each app's `urls.py`, constrain URL parameters with typed path converters (`<int:pk>`, `<uuid:public_id>`, `<slug:slug>`), and generate URLs exclusively via `reverse()`, `redirect()`, or `{% url %}` (using `reverse("orders:list", query={"page": 2})` on Django 5.2+ instead of string concatenation).

```python
# bad - LoginRequiredMixin placed after View (auth bypassed!), mutates on GET, unscoped PK, hardcoded URL
class ArchiveOrderView(View, LoginRequiredMixin):
    def get(self, request, pk):
        Order.objects.filter(pk=pk).update(is_archived=True)
        return HttpResponseRedirect(f"/orders/{pk}/")

# good - LoginRequiredMiddleware active, @require_POST, principal-scoped queryset, named redirect
from django.shortcuts import get_object_or_404, redirect
from django.views.decorators.http import require_POST

@require_POST
def order_archive(request, pk: int):
    order = get_object_or_404(Order.objects.for_user(request.user), pk=pk)
    order_set_archived(order=order, actor=request.user)
    return redirect("orders:detail", pk=order.pk)
```

### Corrections

- `@receiver(post_save, sender=MyModel)` driving app domain logic -> move into an explicit service function or model method - signals hide control flow and miss `.update()` calls.
- `class MyView(View, LoginRequiredMixin):` -> `class MyView(LoginRequiredMixin, View):` (or an FBV under `LoginRequiredMiddleware`) - mixins right of `View` are shadowed by `View.dispatch`.
- Undecorated FBV mutating database rows -> add `@require_POST` - blocks accidental `GET` prefetch mutations and CSRF bypasses.
- `f"/orders/{order.pk}/?tab=items"` -> `reverse("orders:detail", kwargs={"pk": order.pk}, query={"tab": "items"})` - refactor-safe URL generation with proper query encoding (Django 5.2+).

---

## 6. Forms, templates, HTMX, admin, and APIs

### 6.1 Forms

- List editable columns explicitly in `ModelForm.Meta.fields = [...]`; avoid `fields = "__all__"` and `exclude = [...]` on user-facing forms so newly added model columns (such as `is_verified` or `role`) stay protected against mass assignment (Ruff `DJ006`, `DJ007`; [ModelForm field selection](https://docs.djangoproject.com/en/stable/topics/forms/modelforms/#selecting-the-fields-to-use)).
- Scope every relational `ModelChoiceField` and `ModelMultipleChoiceField` queryset inside `Form.__init__` to the acting user or tenant (`self.fields["project"].queryset = Project.objects.for_user(user)`) so attackers cannot bind foreign keys to another tenant's primary keys.
- Render fields uniformly with `{{ form.email.as_field_group }}` (Django 5.0+), customizing `django/forms/field.html` in one place rather than duplicating label, help-text, and error markup across templates ([`as_field_group` docs](https://docs.djangoproject.com/en/stable/ref/forms/api/#django.forms.BoundField.as_field_group)).
- Pass an explicit dictionary of required template variables to `render(request, template, context)` rather than `locals()` (Ruff `DJ003`).

### 6.2 Templates and HTMX

- Keep SQL queries and state mutations out of templates: prepare annotated, eager-loaded querysets or plain dataclasses in Python before calling `render()`.
- Build pagination and filter links with `{% querystring page=page_obj.next_page_number %}` (Django 5.1+; prefixes `"?"` automatically in 6.0+) instead of reconstructing `request.GET` strings by hand ([`querystring` tag](https://docs.djangoproject.com/en/stable/ref/templates/builtins/#querystring)).
- Co-locate reusable UI fragments inside their parent template using Django 6.0's native `{% partialdef row_list inline %} ... {% endpartialdef %}` and render fragments directly via `render(request, "orders/list.html#row_list", context)` (on Django 5.2 LTS, install `django-template-partials` for identical syntax; [Template partials](https://docs.djangoproject.com/en/stable/ref/templates/language/#template-partials)).
- Decorate every URL that returns both a full HTML document and an HTMX fragment (`if request.htmx and not request.htmx.boosted:`) with `@vary_on_headers("HX-Request")` from `django.views.decorators.vary`; omitting `Vary: HX-Request` causes browser and CDN caches to serve unstyled HTML fragments when the user presses Back ([`django-htmx` middleware docs](https://django-htmx.readthedocs.io/en/latest/middleware.html)).
- Configure `<body hx-headers='{"x-csrftoken": "{{ csrf_token }}"}'>` on the base layout so HTMX `hx-post`, `hx-put`, and `hx-delete` requests send Django's CSRF header automatically.

```python
# bad - exclude-only ModelForm (mass assignment risk) + missing Vary: HX-Request corrupts Back button cache
class OrderItemForm(forms.ModelForm):
    class Meta:
        model = OrderItem
        exclude = ["created_at"]

def order_list(request):
    tpl = "orders/list.html#rows" if request.htmx else "orders/list.html"
    return render(request, tpl, {"orders": Order.objects.all()})

# good - explicit fields + tenant-scoped FK queryset + @vary_on_headers("HX-Request") + boosted check
from django.views.decorators.http import require_safe
from django.views.decorators.vary import vary_on_headers

class OrderItemForm(forms.ModelForm):
    class Meta:
        model = OrderItem
        fields = ["product", "quantity"]

    def __init__(self, *args, user, **kwargs) -> None:
        super().__init__(*args, **kwargs)
        self.fields["product"].queryset = Product.objects.for_user(user)

@require_safe
@vary_on_headers("HX-Request")
def order_list(request):
    orders = Order.objects.for_user(request.user).select_related("buyer")
    if request.htmx and not request.htmx.boosted:
        return render(request, "orders/list.html#rows", {"orders": orders})
    return render(request, "orders/list.html", {"orders": orders})
```

### 6.3 Django Admin on production tables

- Set `autocomplete_fields` (or `raw_id_fields`) on every `ForeignKey` and `ManyToManyField` in `ModelAdmin` and `InlineModelAdmin` targeting a table that can exceed 500 rows; the default `<select>` widget loads the entire target table into HTML and exhausts worker memory ([`ModelAdmin` reference](https://docs.djangoproject.com/en/stable/ref/contrib/admin/)).
- Set `list_select_related = ["buyer", "buyer__company"]` explicitly (bare `list_select_related = True` is deprecated in Django 6.1) to cover every relation read by `list_display` columns and `@admin.display` methods.
- Set `show_full_result_count = False` and prefix exact or prefix `search_fields` (`["=id", "^buyer__email"]` instead of leading-wildcard `icontains` across joined tables) on tables past 100,000 rows to skip full-table `COUNT(*)` and sequential scans.

### 6.4 JSON and REST APIs (DRF and Django Ninja)

- Pair every serializer or Pydantic output schema with a matching `select_related`, `Prefetch(..., to_attr=...)`, and `annotate()` queryset in `get_queryset()` or a selector; avoid calling `.count()`, `.filter()`, or `.all()` inside `SerializerMethodField` or `resolve_<field>`, which issues 1 query per serialized item.
- Paginate every list endpoint with cursor pagination or bounded page-number pagination (`max_page_size = 100`) so a single request cannot serialize an unbounded table.
- Define separate input and output schemas/serializers (`OrderCreateInput` versus `OrderOutput`) rather than sharing one `ModelSerializer` with `fields = "__all__"` across reads and writes.

### Corrections

- `ModelForm` with `fields = "__all__"` or `exclude = [...]` -> explicit `fields = [...]` (`DJ006`, `DJ007`).
- Dual-mode HTMX view missing `@vary_on_headers("HX-Request")` -> add `@vary_on_headers("HX-Request")` and check `request.htmx and not request.htmx.boosted` - prevents cached partial pages on browser Back.
- `ModelAdmin` without `autocomplete_fields`/`raw_id_fields` on `user` FK -> add `autocomplete_fields = ["user"]` - stops `<select>` rendering every user row.
- `SerializerMethodField` running `obj.items.count()` -> annotate `Count("items")` on the view's queryset and declare `IntegerField(read_only=True)`.

---

## 7. Async views and background tasks

### 7.1 WSGI versus ASGI and async ORM rules

- Deploy on WSGI (`gunicorn`) unless the service handles WebSockets, Server-Sent Events, streaming responses, or high-concurrency external HTTP fan-out; placing synchronous middleware ahead of an `async def` view under ASGI forces per-request thread-pool hops and pins a worker thread open for exception propagation ([Async support](https://docs.djangoproject.com/en/stable/topics/async/)).
- Mark custom pass-through middleware with `@sync_and_async_middleware` and branch with `iscoroutinefunction(get_response)` so async views execute on the event loop without thread adaptation.
- Inside `async def` views, call `a`-prefixed ORM methods (`aget()`, `afirst()`, `aexists()`, `acount()`, `acreate()`, `asave()`, `async for row in qs:`) and preload every traversed relation up front via `select_related()` or `prefetch_related()`; reading an unfetched foreign key (`order.customer.email`) triggers a synchronous query and raises `SynchronousOnlyOperation` ([Async queries](https://docs.djangoproject.com/en/stable/topics/db/queries/#asynchronous-queries)).
- Keep `DJANGO_ALLOW_ASYNC_UNSAFE` unset in every environment; enabling it exposes thread-bound database connections to concurrent coroutine corruption.
- Replace blocking HTTP and sleep calls (`requests.post`, `time.sleep`) inside `async def` with `httpx.AsyncClient(timeout=...)` and `await asyncio.sleep(...)` (Ruff `ASYNC210`, `ASYNC251`).
- Extract every transactional unit into a synchronous `def` helper and call it via `await sync_to_async(_tx_helper)()`, because `transaction.atomic()` raises `SynchronousOnlyOperation` inside `async def` through Django 6.1.

```python
# bad - unfetched FK, blocking requests, and transaction.atomic() inside async def all fail or block
async def charge_bad(request, order_id: int):
    order = await Order.objects.aget(pk=order_id)
    email = order.customer.email  # SynchronousOnlyOperation
    requests.post("https://psp.example/charge", json={"id": order_id})  # blocks event loop
    with transaction.atomic():  # SynchronousOnlyOperation
        order.status = Order.Status.PAID
        await order.asave()
    return JsonResponse({"email": email})

# good - async HTTP with timeout + synchronous atomic helper invoked through sync_to_async
from functools import partial
import httpx
from asgiref.sync import sync_to_async
from django.db import transaction

def _record_charge(order_id: int, charge_id: str) -> str:
    with transaction.atomic():
        order = Order.objects.select_for_update(of=("self",), no_key=True).select_related("customer").get(pk=order_id)
        if order.status != Order.Status.PAID:
            order.status = Order.Status.PAID
            order.charge_id = charge_id
            order.save(update_fields=["status", "charge_id"])
            transaction.on_commit(partial(send_receipt.enqueue, order_id=order.pk))
        return order.customer.email

async def charge_good(request, order_id: int):
    async with httpx.AsyncClient(timeout=httpx.Timeout(5.0, connect=2.0)) as client:
        resp = await client.post("https://psp.example/charge", json={"id": order_id})
        resp.raise_for_status()
    email = await sync_to_async(_record_charge)(order_id, resp.json()["charge_id"])
    return JsonResponse({"email": email})
```

### 7.2 Background tasks (`django.tasks` and Celery)

- Configure a durable external worker backend in production (`django-tasks` database/RQ/Celery backends for Django 6.0+ `TASKS`, or direct Celery/Dramatiq/Huey); Django 6.0's built-in `ImmediateBackend` (runs inline in the web worker) and `DummyBackend` are for local development and tests only ([Tasks framework](https://docs.djangoproject.com/en/stable/topics/tasks/)).
- Pass JSON-serializable primitive identifiers (`order_id: int` or `public_id: str`) to tasks rather than ORM model instances, and re-fetch fresh state inside the worker; `django.tasks` rejects non-JSON arguments, and serialized model snapshots go stale while sitting in the queue.
- Enqueue tasks via `transaction.on_commit(partial(my_task.enqueue, order_id=order.pk))` (or Celery 5.4+'s `my_task.delay_on_commit(order.pk)`) whenever database rows were written in the same request so the worker reads committed rows.
- Design every task to be idempotent and bounded: guard mutations with `select_for_update()` status checks or `UniqueConstraint` idempotency keys, set explicit execution and HTTP socket timeouts (`soft_time_limit=25, time_limit=30`), and cap retries (`max_retries=5`) with exponential backoff and jitter.

### Corrections

- `with transaction.atomic():` directly inside `async def` -> move DB work into a sync `def` function and `await sync_to_async(fn)(...)` - `atomic()` is sync-only through Django 6.1.
- `send_welcome.delay(user)` or `send_welcome.enqueue(user)` -> pass `user_id=user.pk` inside `transaction.on_commit(...)` - prevents `DoesNotExist` races and stale snapshots.
- `TASKS = {"default": {"BACKEND": "django.tasks.backends.immediate.ImmediateBackend"}}` in production -> configure a persistent worker queue backend - `ImmediateBackend` blocks the HTTP response.

---

## 8. Security hardening

### 8.1 Production settings, transport, and Content Security Policy

- Default `DEBUG` to `False`, and load `SECRET_KEY` (at least 50 random characters), `ALLOWED_HOSTS`, and scheme-prefixed `CSRF_TRUSTED_ORIGINS` (`["https://app.example.com"]`) from required environment variables so missing secrets halt process startup ([Deployment checklist](https://docs.djangoproject.com/en/stable/howto/deployment/checklist/)).
- Rotate signing keys without dropping active sessions by promoting the new key to `SECRET_KEY`, moving the retiring key into `SECRET_KEY_FALLBACKS`, and removing it after `SESSION_COOKIE_AGE` elapses.
- Enforce HTTPS and cookie protections when `not DEBUG`: `SECURE_SSL_REDIRECT = True`, `SESSION_COOKIE_SECURE = True`, `CSRF_COOKIE_SECURE = True`, `SESSION_COOKIE_HTTPONLY = True`, `SESSION_COOKIE_SAMESITE = "Lax"`, `SECURE_HSTS_SECONDS = 31536000`, `SECURE_HSTS_INCLUDE_SUBDOMAINS = True`, and `SECURE_REFERRER_POLICY = "same-origin"` (avoid `"no-referrer"`, which strips the `Origin`/`Referer` headers Django's HTTPS CSRF check inspects).
- Set `SECURE_PROXY_SSL_HEADER = ("HTTP_X_FORWARDED_PROTO", "https")` only when an upstream load balancer overwrites client-supplied `X-Forwarded-Proto` headers and blocks direct ingress to the container; otherwise plain-HTTP clients can spoof HTTPS.
- Enable Content Security Policy: on Django 6.0+, add `django.middleware.csp.ContentSecurityPolicyMiddleware`, `django.template.context_processors.csp`, and `SECURE_CSP` using `from django.utils.csp import CSP` constants (`CSP.SELF`, `CSP.NONE`, `CSP.NONCE`) ([CSP reference](https://docs.djangoproject.com/en/stable/ref/csp/)); on Django 5.2 LTS, install `django-csp>=4.0`. Keep responses that render `{{ csp_nonce }}` out of shared full-page caches so every response receives a fresh nonce.

### 8.2 XSS, SQL injection, and ORM lookup traversal

- Pass a static format string and separate untrusted arguments to `format_html("<span>{}</span>", user_input)` and `format_html_join()`; avoid `mark_safe(f"...")` and `format_html(f"...")` (calling `format_html()` without `args` or `kwargs` raises `TypeError` in Django 6.0+ and bypasses `conditional_escape()` on interpolated strings; [`format_html` docs](https://docs.djangoproject.com/en/stable/ref/utils/#django.utils.html.format_html)).
- Serialize Python data for browser scripts with `{{ payload|json_script:"payload-data" }}` rather than `<script>const d = {{ json_str|safe }};</script>`, which breaks out of the script element on `</script>` substrings ([`json_script` docs](https://docs.djangoproject.com/en/stable/ref/templates/builtins/#json-script)).
- Pass unquoted `%s` placeholders and a separate `params` sequence to `cursor.execute(sql, params)`, `Model.objects.raw(sql, params)`, and `RawSQL(sql, params)`, and avoid deprecated `.extra()` completely (Ruff `S608`, `S610`, `S611`).
- Validate dynamic column or lookup names against a static `frozenset` before passing user input to `.order_by()`, `.values()`, or `.filter()`, and avoid unpacking untrusted query dictionaries into `.filter(**request.GET.dict())`, which exposes relational join side-channels such as `?owner__password__startswith=pbkdf2_`.

### 8.3 Authorization (IDOR), redirects, and webhooks

- Scope every single-object and list query to the authenticated principal's queryset (`get_object_or_404(Invoice.objects.for_user(request.user), pk=pk)`) rather than calling `Invoice.objects.get(pk=pk)` first; unscoped lookups invite forgotten permission checks and leak row existence through `403` versus `404` status differences.
- Validate user-supplied `next` or return URLs with `url_has_allowed_host_and_scheme(next_url, allowed_hosts={request.get_host()}, require_https=request.is_secure())` before redirecting, falling back to a named default route when validation returns `False`.
- Keep `CsrfViewMiddleware` enabled across all cookie-authenticated views. When `@csrf_exempt` is required on an external machine-to-machine webhook, require `POST`, enforce a narrow timestamp replay window (such as 300 seconds), and verify the raw `request.body` HMAC signature with `hmac.compare_digest()`.

```python
# bad - format_html(f"...") XSS/TypeError, .filter(**GET) hash oracle, unscoped IDOR, open redirect
def invoice_bad(request, pk: int):
    badge = format_html(f"<b>{request.GET.get('tag', '')}</b>")
    qs = Invoice.objects.filter(**request.GET.dict()).order_by(request.GET.get("sort", "id"))
    inv = Invoice.objects.get(pk=pk)
    if next_url := request.GET.get("next"):
        return redirect(next_url)
    return render(request, "invoices/detail.html", {"inv": inv, "qs": qs, "badge": badge})

# good - parameterized format_html, allowlisted sort, scoped for_user() queryset, validated redirect
from django.shortcuts import get_object_or_404, redirect, render
from django.utils.encoding import iri_to_uri
from django.utils.html import format_html
from django.utils.http import url_has_allowed_host_and_scheme

ALLOWED_SORTS = frozenset({"created_at", "-created_at", "total_cents"})

def invoice_good(request, pk: int):
    badge = format_html("<b>{}</b>", request.GET.get("tag", ""))
    sort = request.GET.get("sort", "-created_at")
    qs = Invoice.objects.for_user(request.user).order_by(sort if sort in ALLOWED_SORTS else "-created_at")
    inv = get_object_or_404(Invoice.objects.for_user(request.user), pk=pk)
    next_url = request.GET.get("next", "")
    if next_url and url_has_allowed_host_and_scheme(
        next_url, allowed_hosts={request.get_host()}, require_https=request.is_secure()
    ):
        return redirect(iri_to_uri(next_url))
    return render(request, "invoices/detail.html", {"inv": inv, "qs": qs, "badge": badge})
```

### Corrections

- `mark_safe(f"<b>{name}</b>")` or `format_html(f"<b>{name}</b>")` -> `format_html("<b>{}</b>", name)` - escapes untrusted values and avoids Django 6.0 `TypeError`.
- `<script>const data = {{ payload|safe }};</script>` -> `{{ payload|json_script:"payload" }}` - escapes `</script>` breakouts.
- `Model.objects.filter(**request.GET.dict())` -> explicit `django-filter` `FilterSet` or `Form` with allowlisted fields - blocks `__` join traversal leaks.
- `cursor.execute(f"SELECT * FROM t WHERE slug = '{slug}'")` -> `cursor.execute("SELECT * FROM t WHERE slug = %s", [slug])` - parameterizes user input.
- `redirect(request.POST.get("next", "/"))` -> validate with `url_has_allowed_host_and_scheme(...)` first - blocks open redirects.

---

## 9. Testing

### 9.1 Savepoint isolation, `on_commit` callbacks, and factories

- Write tests with `pytest` and `pytest-django` using plain `assert` (or `django.test.TestCase` with `@classmethod def setUpTestData(cls):` when the project standardizes on the built-in runner; [Testing tools](https://docs.djangoproject.com/en/stable/topics/testing/tools/)).
- Keep database tests on default savepoint rollback (`@pytest.mark.django_db` with `transaction=False`); reserve `transaction=True` (`TransactionTestCase`) strictly for tests exercising concurrent database connections or explicit thread locks, because `TransactionTestCase` truncates every database table at teardown and runs 10-50x slower.
- Test `transaction.on_commit()` hooks inside fast default `@pytest.mark.django_db` tests with `django_capture_on_commit_callbacks(execute=True)` (or `self.captureOnCommitCallbacks(execute=True)` on `TestCase`) rather than switching to `transaction=True` ([`pytest-django` helpers](https://pytest-django.readthedocs.io/en/latest/helpers.html)).
- Leave pure unit tests unmarked in `pytest` (or subclass `SimpleTestCase`) so accidental database queries fail immediately instead of touching the database.
- Build test rows dynamically with `model_bakery` (`baker.make`) or `factory_boy` rather than static JSON files in `fixtures/`, which break on schema migrations and couple unrelated tests to shared state.

```python
# bad - transaction=True truncates every table on teardown just to test an on_commit email
@pytest.mark.django_db(transaction=True)
def test_checkout_sends_receipt_slow(client, user, mailoutbox):
    client.force_login(user)
    client.post("/checkout/")
    assert len(mailoutbox) == 1

# good - sub-millisecond savepoint rollback + synchronous on_commit execution + query-count gate
import pytest

@pytest.mark.django_db
def test_checkout_sends_receipt_fast(
    client, user, mailoutbox, django_capture_on_commit_callbacks, django_assert_num_queries
):
    client.force_login(user)
    with django_capture_on_commit_callbacks(execute=True) as callbacks:
        response = client.post("/checkout/")
    assert response.status_code == 302
    assert len(callbacks) == 1
    assert len(mailoutbox) == 1

    with django_assert_num_queries(2):
        list_resp = client.get("/orders/")
    assert list_resp.status_code == 200
```

### 9.2 Suite speedups and determinism

- Override slow infrastructure backends in a root `conftest.py` autouse fixture (or test settings): switch `PASSWORD_HASHERS` to `["django.contrib.auth.hashers.MD5PasswordHasher"]`, `STORAGES["default"]` to `django.core.files.storage.InMemoryStorage` (Django 4.2+), `TASKS["default"]` to `django.tasks.backends.dummy.DummyBackend` (Django 6.0+), and `CACHES["default"]` to `LocMemCache` ([Speeding up tests](https://docs.djangoproject.com/en/stable/topics/testing/overview/#speeding-up-the-tests)).
- Freeze clocks with [`time-machine`](https://github.com/adamchainz/time-machine) rather than `freezegun`, which walks and patches Python module globals in pure Python.
- Lock in N+1 fixes on list views and serializers with `django_assert_num_queries(N)` (or `self.assertNumQueries(N)`), asserting a constant query count across 2 and 5 rows so hidden per-row loops fail immediately.
- Run `pytest --reuse-db -n auto` (`pytest-xdist`) locally and in CI, treating `DeprecationWarning` and `PendingDeprecationWarning` from Django and project packages as errors so version upgrades stay incremental.

```python
# conftest.py - fast, isolated test defaults without maintaining a divergent settings file
import pytest

@pytest.fixture(autouse=True)
def _fast_test_backends(settings) -> None:
    settings.PASSWORD_HASHERS = ["django.contrib.auth.hashers.MD5PasswordHasher"]
    settings.STORAGES = {
        "default": {"BACKEND": "django.core.files.storage.InMemoryStorage"},
        "staticfiles": {"BACKEND": "django.contrib.staticfiles.storage.StaticFilesStorage"},
    }
```

### Corrections

- `@pytest.mark.django_db(transaction=True)` used only for `on_commit` -> `@pytest.mark.django_db` + `with django_capture_on_commit_callbacks(execute=True):` - avoids full-schema `TRUNCATE`.
- `fixtures = ["users.json", "orders.json"]` -> `baker.make("orders.Order", buyer=user)` - survives migrations and builds only what the test reads.
- `TestCase.setUp(self)` creating shared read-only rows per test -> `@classmethod def setUpTestData(cls):` - runs once per class instead of once per test method.

---

## 10. Tooling, CI gates, and production operations

### 10.1 Linting, typing, and upgrade automation

Configure Python and Django tooling in one `pyproject.toml`:

- Enable Ruff with `DJ` (`flake8-django`), `UP` (`pyupgrade`), `B` (`bugbear`), `S` (`bandit`), `ASYNC`, `PT` (`pytest-style`), `SIM`, and `I` (`isort`), excluding generated `*/migrations/*` from stylistic rewrites.
- Run `mypy` with [`django-stubs`](https://github.com/typeddjango/django-stubs) (`plugins = ["mypy_django_plugin.main"]`), calling `django_stubs_ext.monkeypatch()` early in `config/settings.py` so runtime `models.QuerySet[Order]` subscripting works cleanly on Python 3.12+.
- Run [`django-upgrade`](https://github.com/adamchainz/django-upgrade) (`--target-version 5.2` or `6.0`) across `*.py` to rewrite deprecated Django idioms mechanically, [`djade`](https://github.com/adamchainz/djade) to format Django template tags, and [`djlint`](https://www.djlint.com/) (`profile = "django"`) to catch malformed HTML and template anti-patterns.

```toml
[tool.ruff]
target-version = "py312"
extend-exclude = ["*/migrations/*"]

[tool.ruff.lint]
select = ["E", "W", "F", "I", "UP", "B", "SIM", "C4", "DJ", "S", "ASYNC", "PT"]

[tool.ruff.lint.per-file-ignores]
"**/tests/**/*.py" = ["S101", "S105", "S106"]

[tool.mypy]
python_version = "3.12"
plugins = ["mypy_django_plugin.main"]
strict = true

[tool.django-stubs]
django_settings_module = "config.settings"
strict_settings = true

[tool.pytest.ini_options]
DJANGO_SETTINGS_MODULE = "config.settings"
addopts = "--reuse-db --strict-markers --strict-config"
filterwarnings = ["error::DeprecationWarning", "error::PendingDeprecationWarning"]

[tool.djlint]
profile = "django"
```

### 10.2 Required CI pipeline checks

Run all six gates on every pull request:

1. `uv run ruff check` and `uv run ruff format --check`
2. `uv run djade --target-version 6.0 --check templates/` and `uv run djlint templates/ --lint`
3. `uv run mypy .`
4. `uv run python manage.py makemigrations --check --dry-run` (plus `django-linear-migrations` check)
5. `uv run python -Werror manage.py check --deploy --fail-level WARNING` (with production-like env vars)
6. `uv run pytest`

### 10.3 Static files, user media, caching, and health probes

- Serve static assets with `CompressedManifestStaticFilesStorage` (`STORAGES["staticfiles"]`) through WhiteNoise (`WhiteNoiseMiddleware` placed right after `SecurityMiddleware`) or a CDN so immutable hashed filenames cache indefinitely ([WhiteNoise docs](https://whitenoise.readthedocs.io/en/latest/django.html)).
- Store user-uploaded media (`STORAGES["default"]`) in external object storage (`django-storages` S3, R2, or GCS) with `file_overwrite = False`, private ACLs, `Content-Disposition: attachment` for untrusted types, and a dedicated cookie-less domain (`media.example-usercontent.com`) so uploaded SVG or HTML files cannot execute script in the application origin.
- Cache plain primitives, dicts, or rendered HTML fragments in `RedisCache` with an explicit `KEY_PREFIX`, socket timeout, and `VERSION` integer (increment `VERSION` when cached schemas change across deploys). Keep public `@cache_page` views free of `request.session`, `request.user`, and `{% csrf_token %}` reads; touching the session adds `Vary: Cookie` and either fragments the shared cache per user or risks caching authenticated markup if middleware ordering is wrong ([Using `Vary` headers](https://docs.djangoproject.com/en/stable/topics/cache/#using-vary-headers)).
- Set PostgreSQL session guardrails in `DATABASES["default"]["OPTIONS"]["options"]`: `statement_timeout=5000` (5 s), `lock_timeout=2000` (2 s), and `idle_in_transaction_session_timeout=15000` (15 s) so runaway queries and blocked DDL fail fast instead of exhausting worker pools.
- Expose two separate operational probes (both marked `@login_not_required`): a dependency-free liveness route (`/healthz`) returning `200 OK` from Python memory so transient database blips do not trigger orchestrator container restarts, and a readiness route (`/readyz`) running `SELECT 1` so load balancers drain unhealthy instances cleanly.

---

## 11. Version-sensitive facts and ecosystem calls

### 11.1 Django 4.2 LTS through 6.1 changes

Verify the project's pinned Django version in `pyproject.toml` before applying version-gated syntax.

| Feature or setting | Added / changed | Removed / enforced | Practical rule |
|---|---|---|---|
| Python floor | 5.0-5.2: `3.10+`; 6.0-6.1: `3.12+` | - | Pin `requires-python = ">=3.12"` for Django 6.x |
| `STORAGES` dict | 4.2 | `DEFAULT_FILE_STORAGE` & `STATICFILES_STORAGE` removed in 5.1 | Always define both `"default"` and `"staticfiles"` in `STORAGES` |
| `Meta.index_together` | Deprecated in 4.2 | Removed in 5.1 | Use `Meta.indexes = [models.Index(...)]` |
| `Field.db_default` & `GeneratedField` | 5.0 | Refreshed via `RETURNING` on `save()` in 6.0 | Pair `default=` with `db_default=` on `NOT NULL` columns |
| `BoundField.as_field_group()` | 5.0 | Transitional `DjangoDivFormRenderer` removed in 6.0 | Render fields with `{{ field.as_field_group }}` |
| `LogoutView` HTTP verb | Deprecated `GET` in 4.1 | `GET` removed in 5.0 (`POST` only) | Submit logout via `<form method="post">` with `{% csrf_token %}` |
| `LoginRequiredMiddleware` & `{% querystring %}` | 5.1 | `querystring` always prefixes `"?"` in 6.0 | Fail closed with `LoginRequiredMiddleware` + `@login_not_required` |
| PostgreSQL `OPTIONS["pool"]` | 5.1 | - | Install `psycopg[pool]` and keep `CONN_MAX_AGE = 0` |
| `CheckConstraint(condition=...)` | `condition=` in 5.1 | `check=` & positional constraint args removed in 6.0 | Write `CheckConstraint(condition=Q(...), name="...")` |
| `Model.save()` positional args | Deprecated in 5.1 | Removed in 6.0 | Pass keyword args: `obj.save(update_fields=["status"])` |
| `format_html()` without args | Deprecated in 5.0 | Raises `TypeError` in 6.0 | Write `format_html("<b>{}</b>", val)`; use `mark_safe` for static literals |
| `forms.URLField` default scheme | `assume_scheme` in 5.0 | Defaults to `"https"` in 6.0 (`FORMS_URLFIELD_ASSUME_HTTPS` removed) | Drop transitional `FORMS_URLFIELD_ASSUME_HTTPS` on 6.0+ |
| `CompositePrimaryKey` & `shell` auto-imports | 5.2 LTS | `shell` imports common utilities too in 6.0 | Restrict composite PKs to leaf/join tables without Admin or inbound FKs |
| `DEFAULT_AUTO_FIELD` default | `BigAutoField` in 6.0 | - | Keep `AppConfig.default_auto_field` explicit on reusable apps |
| Template partials (`{% partialdef %}`), `django.tasks`, native CSP | 6.0 | `{% csp_nonce_attr %}` added in 6.1 | Use native partials/CSP on 6.0+; use `django-template-partials`/`django-csp` on 5.2 LTS |
| `QuerySet.fetch_mode()`, `DB_CASCADE`, `MAILERS` | 6.1 | Bare `.select_related()` & flat `EMAIL_*` deprecated in 6.1 (removal in Django 2028) | Pass explicit fields to `select_related("fk")` and adopt `MAILERS` on 6.1+ |

### 11.2 Calls this file makes where the ecosystem splits

- **Domain logic placement.** HackSoft puts every write in `services.py` and complex reads in `selectors.py`; Luke Plant and Carlton Gibson favor model methods and custom `QuerySet` managers without wrapping trivial CRUD. This file uses custom `QuerySet` managers (`as_manager()`) for composable reads and explicit service functions for multi-model writes and external side effects, avoiding signals in both styles.
- **Function-based views versus class-based views.** Django ships generic CBVs; many seasoned maintainers default to FBVs because CBV mixin hierarchies obscure control flow and security checks. This file defaults to FBVs and bounds CBVs to flat inheritance with leftmost auth mixins when a codebase already uses them.
- **Single `settings.py` versus split `settings/` package.** Split settings modules with `from .base import *` remain common in older templates; Twelve-Factor environment-driven `config/settings.py` (paired with `conftest.py` test overrides) avoids star-import bugs and dev/prod drift. This file uses one `config/settings.py`.
- **Django REST Framework versus Django Ninja.** DRF owns the broadest synchronous plugin ecosystem (`ViewSet`, `django-filter`, `drf-spectacular`); Django Ninja gives typed Pydantic v2 validation, native `async def` support, and faster serialization. Match the existing project, or pick DRF for CRUD-heavy WSGI admin APIs and Django Ninja for greenfield typed or async APIs.
- **`pytest-django` versus `django.test.TestCase`.** Both wrap tests in fast savepoints by default. This file defaults to `pytest-django` with `model_bakery`/`factory_boy` for concise fixtures and `assert` introspection, while honoring `django.test.TestCase` + `setUpTestData` in stdlib-only repositories.

---

## Binding rules (restated)

- Define a custom `User` model (`AUTH_USER_MODEL`) before the first migration on greenfield projects; ask the human before swapping an already-migrated `auth.User`.
- Enforce data invariants in the database with `Meta.constraints`, explicit `on_delete`, and transactions rather than `Model.clean()` alone.
- Ship column removals, renames, and large-table indexes as expand-and-contract steps (`SeparateDatabaseAndState`, `AddIndexConcurrently` with `atomic = False`).
- Scope every object lookup to the principal's queryset (`for_user(request.user)`) and preload traversed relations (`select_related`, `prefetch_related`).
- Defer external network I/O, emails, and background task enqueueing to `transaction.on_commit()` using primitive primary keys.
- Gate every change with `ruff check`, `mypy`, `manage.py check --deploy`, `manage.py makemigrations --check --dry-run`, and the test suite before committing.

*2026-12-20 - Gemini Carbon (Cursor agent). Distilled from parallel subagent research across official Django 5.2 LTS, 6.0, and 6.1 documentation, HackSoft Django Styleguide, Luke Plant's Django Views - The Right Way, Adam Johnson's Django DX and testing guides, Haki Benita's ORM and PostgreSQL migration references, and the OWASP Django Security Cheat Sheet.*

