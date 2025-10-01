import { Migration } from '@mikro-orm/migrations';

export class Migration20250918051911 extends Migration {

  override async up(): Promise<void> {
    this.addSql(`create table if not exists "vendor_oos_product" ("id" text not null, "sales_channel_id" text not null, "product_id" text not null, "created_at" timestamptz not null default now(), "updated_at" timestamptz not null default now(), "deleted_at" timestamptz null, constraint "vendor_oos_product_pkey" primary key ("id"));`);
    this.addSql(`CREATE INDEX IF NOT EXISTS "IDX_vendor_oos_product_deleted_at" ON "vendor_oos_product" (deleted_at) WHERE deleted_at IS NULL;`);

    this.addSql(`create table if not exists "vendor_oos_variant" ("id" text not null, "sales_channel_id" text not null, "variant_id" text not null, "created_at" timestamptz not null default now(), "updated_at" timestamptz not null default now(), "deleted_at" timestamptz null, constraint "vendor_oos_variant_pkey" primary key ("id"));`);
    this.addSql(`CREATE INDEX IF NOT EXISTS "IDX_vendor_oos_variant_deleted_at" ON "vendor_oos_variant" (deleted_at) WHERE deleted_at IS NULL;`);

    this.addSql(`create table if not exists "vendor_visibility_collection" ("id" text not null, "sales_channel_id" text not null, "collection_id" text not null, "created_at" timestamptz not null default now(), "updated_at" timestamptz not null default now(), "deleted_at" timestamptz null, constraint "vendor_visibility_collection_pkey" primary key ("id"));`);
    this.addSql(`CREATE INDEX IF NOT EXISTS "IDX_vendor_visibility_collection_deleted_at" ON "vendor_visibility_collection" (deleted_at) WHERE deleted_at IS NULL;`);

    this.addSql(`create table if not exists "vendor_visibility_product" ("id" text not null, "sales_channel_id" text not null, "product_id" text not null, "created_at" timestamptz not null default now(), "updated_at" timestamptz not null default now(), "deleted_at" timestamptz null, constraint "vendor_visibility_product_pkey" primary key ("id"));`);
    this.addSql(`CREATE INDEX IF NOT EXISTS "IDX_vendor_visibility_product_deleted_at" ON "vendor_visibility_product" (deleted_at) WHERE deleted_at IS NULL;`);

    this.addSql(`create table if not exists "vendor_visibility_variant" ("id" text not null, "sales_channel_id" text not null, "variant_id" text not null, "created_at" timestamptz not null default now(), "updated_at" timestamptz not null default now(), "deleted_at" timestamptz null, constraint "vendor_visibility_variant_pkey" primary key ("id"));`);
    this.addSql(`CREATE INDEX IF NOT EXISTS "IDX_vendor_visibility_variant_deleted_at" ON "vendor_visibility_variant" (deleted_at) WHERE deleted_at IS NULL;`);
  }

  override async down(): Promise<void> {
    this.addSql(`drop table if exists "vendor_oos_product" cascade;`);

    this.addSql(`drop table if exists "vendor_oos_variant" cascade;`);

    this.addSql(`drop table if exists "vendor_visibility_collection" cascade;`);

    this.addSql(`drop table if exists "vendor_visibility_product" cascade;`);

    this.addSql(`drop table if exists "vendor_visibility_variant" cascade;`);
  }

}
