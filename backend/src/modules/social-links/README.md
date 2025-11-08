# Social Links Module

This module allows vendors to manage their social media links that will be displayed in their sales channel storefront.

## Data Model

The module stores social media links for each sales channel:
- `discord` - Discord server link
- `telegram` - Telegram channel/group link
- `tiktok` - TikTok profile link
- `youtube` - YouTube channel link
- `twitch` - Twitch channel link
- `instagram` - Instagram profile link

## API Endpoints

### Vendor Endpoints (Authenticated)

#### GET /store/vendor/social-links
Get social media links for the authenticated vendor's sales channel.

**Authentication:** Required (vendor customer)

**Response:**
```json
{
  "social_links": {
    "id": "scsl_123",
    "sales_channel_id": "sc_123",
    "discord": "https://discord.gg/...",
    "telegram": "https://t.me/...",
    "tiktok": "https://tiktok.com/@...",
    "youtube": "https://youtube.com/...",
    "twitch": "https://twitch.tv/...",
    "instagram": "https://instagram.com/..."
  }
}
```

#### PUT /store/vendor/social-links
Update social media links for the authenticated vendor's sales channel.

**Authentication:** Required (vendor customer)

**Request Body:**
```json
{
  "discord": "https://discord.gg/...",
  "telegram": "https://t.me/...",
  "tiktok": "https://tiktok.com/@...",
  "youtube": "https://youtube.com/...",
  "twitch": "https://twitch.tv/...",
  "instagram": "https://instagram.com/..."
}
```

All fields are optional. Pass `null` to clear a field.

### Public Endpoints

#### GET /store/social-links/:sales_channel_id
Get social media links for a specific sales channel (public access).

**Authentication:** Not required

**Response:** Same as vendor GET endpoint

## Database Migration

Generate the migration:
```bash
npx medusa db:generate socialLinksModuleService
```

Run the migration:
```bash
npx medusa db:migrate
```

## Link to Sales Channel

The module is linked to the Sales Channel module with a read-only relationship based on `sales_channel_id`.
