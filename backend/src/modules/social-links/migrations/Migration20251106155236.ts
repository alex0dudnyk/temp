import { Migration } from '@mikro-orm/migrations';

export class Migration20251106155236 extends Migration {

  override async up(): Promise<void> {
    this.addSql(`alter table if exists "sales_channel_social_links" drop constraint if exists "sales_channel_social_links_sales_channel_id_unique";`);
    this.addSql(`create table if not exists "sales_channel_social_links" ("id" text not null, "sales_channel_id" text not null, "discord" text null, "telegram" text null, "tiktok" text null, "youtube" text null, "twitch" text null, "instagram" text null, "created_at" timestamptz not null default now(), "updated_at" timestamptz not null default now(), "deleted_at" timestamptz null, constraint "sales_channel_social_links_pkey" primary key ("id"));`);
    this.addSql(`CREATE UNIQUE INDEX IF NOT EXISTS "IDX_sales_channel_social_links_sales_channel_id_unique" ON "sales_channel_social_links" (sales_channel_id) WHERE deleted_at IS NULL;`);
    this.addSql(`CREATE INDEX IF NOT EXISTS "IDX_sales_channel_social_links_deleted_at" ON "sales_channel_social_links" (deleted_at) WHERE deleted_at IS NULL;`);
  }

  override async down(): Promise<void> {
    this.addSql(`drop table if exists "sales_channel_social_links" cascade;`);
  }

}
