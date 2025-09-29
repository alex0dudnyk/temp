import { Migration } from '@mikro-orm/migrations';

export class Migration20250921165522 extends Migration {

  override async up(): Promise<void> {
    this.addSql(`alter table if exists "vendor_visibility_variant" drop constraint if exists "vendor_visibility_variant_variant_id_sales_channel_id_unique";`);
    this.addSql(`alter table if exists "vendor_visibility_product" drop constraint if exists "vendor_visibility_product_product_id_sales_channel_id_unique";`);
    this.addSql(`alter table if exists "vendor_visibility_collection" drop constraint if exists "vendor_visibility_collection_collection_id_sales_channel_id_unique";`);
    this.addSql(`alter table if exists "vendor_oos_variant" drop constraint if exists "vendor_oos_variant_variant_id_sales_channel_id_unique";`);
    this.addSql(`alter table if exists "vendor_oos_product" drop constraint if exists "vendor_oos_product_product_id_sales_channel_id_unique";`);
    this.addSql(`CREATE UNIQUE INDEX IF NOT EXISTS "IDX_vendor_oos_product_product_id_sales_channel_id_unique" ON "vendor_oos_product" (product_id, sales_channel_id) WHERE deleted_at IS NULL;`);

    this.addSql(`CREATE UNIQUE INDEX IF NOT EXISTS "IDX_vendor_oos_variant_variant_id_sales_channel_id_unique" ON "vendor_oos_variant" (variant_id, sales_channel_id) WHERE deleted_at IS NULL;`);

    this.addSql(`CREATE UNIQUE INDEX IF NOT EXISTS "IDX_vendor_visibility_collection_collection_id_sales_channel_id_unique" ON "vendor_visibility_collection" (collection_id, sales_channel_id) WHERE deleted_at IS NULL;`);

    this.addSql(`CREATE UNIQUE INDEX IF NOT EXISTS "IDX_vendor_visibility_product_product_id_sales_channel_id_unique" ON "vendor_visibility_product" (product_id, sales_channel_id) WHERE deleted_at IS NULL;`);

    this.addSql(`CREATE UNIQUE INDEX IF NOT EXISTS "IDX_vendor_visibility_variant_variant_id_sales_channel_id_unique" ON "vendor_visibility_variant" (variant_id, sales_channel_id) WHERE deleted_at IS NULL;`);
  }

  override async down(): Promise<void> {
    this.addSql(`drop index if exists "IDX_vendor_oos_product_product_id_sales_channel_id_unique";`);

    this.addSql(`drop index if exists "IDX_vendor_oos_variant_variant_id_sales_channel_id_unique";`);

    this.addSql(`drop index if exists "IDX_vendor_visibility_collection_collection_id_sales_channel_id_unique";`);

    this.addSql(`drop index if exists "IDX_vendor_visibility_product_product_id_sales_channel_id_unique";`);

    this.addSql(`drop index if exists "IDX_vendor_visibility_variant_variant_id_sales_channel_id_unique";`);
  }

}
