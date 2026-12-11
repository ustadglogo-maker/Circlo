-- Circlo initial D1 schema migration
-- Re-runnable initial migration, captured from the applied D1 schema.
PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS ad_budgets (
 campaign_id TEXT PRIMARY KEY REFERENCES ad_campaigns(id) ON DELETE CASCADE,
 funded_minor INTEGER NOT NULL DEFAULT 0 CHECK(funded_minor >= 0),
 spent_minor INTEGER NOT NULL DEFAULT 0 CHECK(spent_minor >= 0),
 reserved_minor INTEGER NOT NULL DEFAULT 0 CHECK(reserved_minor >= 0),
 refunded_minor INTEGER NOT NULL DEFAULT 0 CHECK(refunded_minor >= 0),
 currency TEXT NOT NULL, updated_at INTEGER NOT NULL DEFAULT (unixepoch()),
 CHECK(spent_minor + reserved_minor <= funded_minor)
);

CREATE TABLE IF NOT EXISTS ad_campaigns (
 id TEXT PRIMARY KEY, advertiser_id TEXT NOT NULL REFERENCES users(id), name TEXT NOT NULL,
 status TEXT NOT NULL DEFAULT 'draft' CHECK(status IN ('draft','in_review','active','paused','completed','rejected','stopped')),
 starts_at INTEGER, ends_at INTEGER, duration_days INTEGER NOT NULL DEFAULT 1 CHECK(duration_days BETWEEN 1 AND 30),
 daily_budget_minor INTEGER NOT NULL DEFAULT 0 CHECK(daily_budget_minor >= 0),
 total_budget_minor INTEGER NOT NULL CHECK(total_budget_minor >= 0), currency TEXT NOT NULL,
 bid_cpm_minor INTEGER, bid_cpc_minor INTEGER, created_at INTEGER NOT NULL DEFAULT (unixepoch()), updated_at INTEGER NOT NULL DEFAULT (unixepoch())
);

CREATE TABLE IF NOT EXISTS ad_clicks (
 id TEXT PRIMARY KEY, campaign_id TEXT NOT NULL REFERENCES ad_campaigns(id), viewer_id TEXT NOT NULL REFERENCES users(id),
 destination_url TEXT, invalid_traffic INTEGER NOT NULL DEFAULT 0 CHECK(invalid_traffic IN (0,1)),
 created_at INTEGER NOT NULL DEFAULT (unixepoch())
);

CREATE TABLE IF NOT EXISTS ad_creatives (
 id TEXT PRIMARY KEY, campaign_id TEXT NOT NULL REFERENCES ad_campaigns(id) ON DELETE CASCADE,
 headline TEXT NOT NULL, body TEXT, destination_url TEXT, media_key TEXT, status TEXT NOT NULL DEFAULT 'pending',
 created_at INTEGER NOT NULL DEFAULT (unixepoch())
);

CREATE TABLE IF NOT EXISTS ad_impressions (
 id TEXT PRIMARY KEY, campaign_id TEXT NOT NULL REFERENCES ad_campaigns(id), creative_id TEXT REFERENCES ad_creatives(id),
 viewer_id TEXT NOT NULL REFERENCES users(id), placement_key TEXT NOT NULL,
 visible_percent INTEGER NOT NULL CHECK(visible_percent BETWEEN 0 AND 100),
 visible_ms INTEGER NOT NULL CHECK(visible_ms >= 0), billable INTEGER NOT NULL DEFAULT 0 CHECK(billable IN (0,1)),
 invalid_traffic INTEGER NOT NULL DEFAULT 0 CHECK(invalid_traffic IN (0,1)),
 created_at INTEGER NOT NULL DEFAULT (unixepoch())
);

CREATE TABLE IF NOT EXISTS ad_placements (
 id TEXT PRIMARY KEY, placement_key TEXT NOT NULL UNIQUE, enabled INTEGER NOT NULL DEFAULT 1 CHECK(enabled IN (0,1)),
 feed_interval_posts INTEGER NOT NULL DEFAULT 6 CHECK(feed_interval_posts >= 1),
 frequency_cap_daily INTEGER NOT NULL DEFAULT 3 CHECK(frequency_cap_daily >= 0),
 minimum_duration_days INTEGER NOT NULL DEFAULT 1 CHECK(minimum_duration_days BETWEEN 1 AND 30),
 maximum_duration_days INTEGER NOT NULL DEFAULT 30 CHECK(maximum_duration_days BETWEEN minimum_duration_days AND 30)
);

CREATE TABLE IF NOT EXISTS ad_reviews (
 id TEXT PRIMARY KEY, campaign_id TEXT NOT NULL REFERENCES ad_campaigns(id) ON DELETE CASCADE,
 reviewer_id TEXT REFERENCES users(id), decision TEXT NOT NULL CHECK(decision IN ('approved','rejected','changes_requested')),
 reason TEXT, created_at INTEGER NOT NULL DEFAULT (unixepoch())
);

CREATE TABLE IF NOT EXISTS ad_targeting (
 campaign_id TEXT PRIMARY KEY REFERENCES ad_campaigns(id) ON DELETE CASCADE,
 countries_json TEXT, regions_json TEXT, interests_json TEXT, age_min INTEGER, age_max INTEGER,
 audience_type TEXT NOT NULL DEFAULT 'all', CHECK(age_min IS NULL OR age_min >= 13),
 CHECK(age_max IS NULL OR age_max >= age_min)
);

CREATE TABLE IF NOT EXISTS ad_transactions (
 id TEXT PRIMARY KEY, campaign_id TEXT NOT NULL REFERENCES ad_campaigns(id),
 advertiser_id TEXT NOT NULL REFERENCES users(id), kind TEXT NOT NULL CHECK(kind IN ('fund','spend','refund','credit','adjustment')),
 amount_minor INTEGER NOT NULL CHECK(amount_minor > 0), currency TEXT NOT NULL,
 reference_id TEXT, idempotency_key TEXT NOT NULL UNIQUE, created_at INTEGER NOT NULL DEFAULT (unixepoch())
);

CREATE TABLE IF NOT EXISTS admin_audit_logs (
 id TEXT PRIMARY KEY, admin_id TEXT NOT NULL REFERENCES users(id), action TEXT NOT NULL,
 target_type TEXT, target_id TEXT, reason TEXT, before_json TEXT, after_json TEXT,
 created_at INTEGER NOT NULL DEFAULT (unixepoch())
);

CREATE TABLE IF NOT EXISTS announcements (
 id TEXT PRIMARY KEY, title TEXT NOT NULL, body TEXT NOT NULL,
 status TEXT NOT NULL DEFAULT 'draft' CHECK(status IN ('draft','published','archived')),
 starts_at INTEGER, ends_at INTEGER, created_by TEXT NOT NULL REFERENCES users(id),
 created_at INTEGER NOT NULL DEFAULT (unixepoch()), updated_at INTEGER NOT NULL DEFAULT (unixepoch())
);

CREATE TABLE IF NOT EXISTS blocks (
 blocker_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE, blocked_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 created_at INTEGER NOT NULL DEFAULT (unixepoch()), PRIMARY KEY(blocker_id,blocked_id), CHECK(blocker_id <> blocked_id)
);

CREATE TABLE IF NOT EXISTS boost_purchases (
 id TEXT PRIMARY KEY, user_id TEXT NOT NULL REFERENCES users(id), post_id TEXT REFERENCES posts(id),
 amount_minor INTEGER NOT NULL CHECK(amount_minor > 0), currency TEXT NOT NULL, reach_target INTEGER,
 status TEXT NOT NULL DEFAULT 'pending' CHECK(status IN ('pending','active','completed','cancelled','refunded')),
 starts_at INTEGER, ends_at INTEGER, idempotency_key TEXT NOT NULL UNIQUE, created_at INTEGER NOT NULL DEFAULT (unixepoch())
);

CREATE TABLE IF NOT EXISTS coin_packs (
 id TEXT PRIMARY KEY, coins INTEGER NOT NULL UNIQUE CHECK(coins > 0), price_minor INTEGER NOT NULL CHECK(price_minor >= 0),
 currency TEXT NOT NULL DEFAULT 'NGN', active INTEGER NOT NULL DEFAULT 1 CHECK(active IN (0,1)), sort_order INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS comments (
 id TEXT PRIMARY KEY, post_id TEXT NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
 user_id TEXT NOT NULL REFERENCES users(id), parent_id TEXT REFERENCES comments(id),
 body TEXT NOT NULL, status TEXT NOT NULL DEFAULT 'visible' CHECK(status IN ('visible','hidden','deleted')),
 created_at INTEGER NOT NULL DEFAULT (unixepoch()), updated_at INTEGER NOT NULL DEFAULT (unixepoch())
);

CREATE TABLE IF NOT EXISTS conversation_members (
 conversation_id TEXT NOT NULL REFERENCES conversations(id) ON DELETE CASCADE,
 user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE, joined_at INTEGER NOT NULL DEFAULT (unixepoch()),
 PRIMARY KEY(conversation_id,user_id)
);

CREATE TABLE IF NOT EXISTS conversations (
 id TEXT PRIMARY KEY, created_at INTEGER NOT NULL DEFAULT (unixepoch()), updated_at INTEGER NOT NULL DEFAULT (unixepoch())
);

CREATE TABLE IF NOT EXISTS creator_approvals (
 user_id TEXT PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
 status TEXT NOT NULL DEFAULT 'pending' CHECK(status IN ('pending','approved','rejected','revoked')),
 reviewed_by TEXT REFERENCES users(id), reason TEXT, reviewed_at INTEGER, created_at INTEGER NOT NULL DEFAULT (unixepoch())
);

CREATE TABLE IF NOT EXISTS distribution_rules (
 id TEXT PRIMARY KEY, account_type TEXT NOT NULL, organic_reach_cap INTEGER NOT NULL CHECK(organic_reach_cap >= 0),
 enabled INTEGER NOT NULL DEFAULT 1 CHECK(enabled IN (0,1)), updated_at INTEGER NOT NULL DEFAULT (unixepoch()),
 UNIQUE(account_type)
);

CREATE TABLE IF NOT EXISTS donations (
 id TEXT PRIMARY KEY, sender_id TEXT NOT NULL REFERENCES users(id), creator_id TEXT NOT NULL REFERENCES users(id),
 amount_minor INTEGER NOT NULL CHECK(amount_minor > 0), currency TEXT NOT NULL,
 platform_cut_minor INTEGER NOT NULL CHECK(platform_cut_minor >= 0), creator_share_minor INTEGER NOT NULL CHECK(creator_share_minor >= 0),
 applied_percentage REAL NOT NULL, status TEXT NOT NULL DEFAULT 'completed' CHECK(status IN ('pending','completed','refunded','failed')),
 idempotency_key TEXT NOT NULL UNIQUE, created_at INTEGER NOT NULL DEFAULT (unixepoch())
);

CREATE TABLE IF NOT EXISTS follows (
 follower_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE, following_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 created_at INTEGER NOT NULL DEFAULT (unixepoch()), PRIMARY KEY(follower_id,following_id), CHECK(follower_id <> following_id)
);

CREATE TABLE IF NOT EXISTS gift_catalog (
 id TEXT PRIMARY KEY, name TEXT NOT NULL UNIQUE, coin_price INTEGER NOT NULL CHECK(coin_price > 0),
 icon_key TEXT, active INTEGER NOT NULL DEFAULT 1 CHECK(active IN (0,1)), sort_order INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS gifts (
 id TEXT PRIMARY KEY, sender_id TEXT NOT NULL REFERENCES users(id), creator_id TEXT NOT NULL REFERENCES users(id),
 gift_id TEXT NOT NULL REFERENCES gift_catalog(id), quantity INTEGER NOT NULL DEFAULT 1 CHECK(quantity > 0),
 coins_spent INTEGER NOT NULL CHECK(coins_spent > 0), platform_cut_coins INTEGER NOT NULL CHECK(platform_cut_coins >= 0),
 creator_share_coins INTEGER NOT NULL CHECK(creator_share_coins >= 0), applied_percentage REAL NOT NULL,
 idempotency_key TEXT NOT NULL UNIQUE, created_at INTEGER NOT NULL DEFAULT (unixepoch())
);

CREATE TABLE IF NOT EXISTS messages (
 id TEXT PRIMARY KEY, conversation_id TEXT NOT NULL REFERENCES conversations(id) ON DELETE CASCADE,
 sender_id TEXT NOT NULL REFERENCES users(id), body TEXT NOT NULL DEFAULT '', media_key TEXT,
 created_at INTEGER NOT NULL DEFAULT (unixepoch()), edited_at INTEGER, deleted_at INTEGER
);

CREATE TABLE IF NOT EXISTS moderation_actions (
 id TEXT PRIMARY KEY, moderator_id TEXT NOT NULL REFERENCES users(id), target_user_id TEXT REFERENCES users(id),
 target_post_id TEXT REFERENCES posts(id), action TEXT NOT NULL, reason TEXT NOT NULL,
 expires_at INTEGER, created_at INTEGER NOT NULL DEFAULT (unixepoch())
);

CREATE TABLE IF NOT EXISTS notifications (
 id TEXT PRIMARY KEY, user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 actor_id TEXT REFERENCES users(id), kind TEXT NOT NULL, entity_id TEXT, payload_json TEXT,
 read_at INTEGER, created_at INTEGER NOT NULL DEFAULT (unixepoch())
);

CREATE TABLE IF NOT EXISTS payment_webhook_events (
 id TEXT PRIMARY KEY, provider TEXT NOT NULL, event_id TEXT NOT NULL, event_type TEXT NOT NULL,
 payload_json TEXT NOT NULL, processed_at INTEGER, received_at INTEGER NOT NULL DEFAULT (unixepoch()),
 UNIQUE(provider,event_id)
);

CREATE TABLE IF NOT EXISTS payments (
 id TEXT PRIMARY KEY, user_id TEXT NOT NULL REFERENCES users(id), provider TEXT NOT NULL,
 provider_reference TEXT NOT NULL UNIQUE, purpose TEXT NOT NULL, amount_minor INTEGER NOT NULL CHECK(amount_minor > 0),
 currency TEXT NOT NULL, status TEXT NOT NULL DEFAULT 'pending' CHECK(status IN ('pending','verified','failed','refunded','disputed')),
 idempotency_key TEXT NOT NULL UNIQUE, verified_at INTEGER, created_at INTEGER NOT NULL DEFAULT (unixepoch())
);

CREATE TABLE IF NOT EXISTS post_media (
 id TEXT PRIMARY KEY, post_id TEXT NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
 object_key TEXT NOT NULL, media_type TEXT NOT NULL CHECK(media_type IN ('image','video','audio','file')),
 mime_type TEXT, byte_size INTEGER CHECK(byte_size IS NULL OR byte_size >= 0), sort_order INTEGER NOT NULL DEFAULT 0,
 created_at INTEGER NOT NULL DEFAULT (unixepoch())
);

CREATE TABLE IF NOT EXISTS posts (
 id TEXT PRIMARY KEY, user_id TEXT NOT NULL REFERENCES users(id), body TEXT NOT NULL DEFAULT '',
 visibility TEXT NOT NULL DEFAULT 'public' CHECK(visibility IN ('public','followers','private')),
 status TEXT NOT NULL DEFAULT 'published' CHECK(status IN ('draft','published','hidden','deleted')),
 created_at INTEGER NOT NULL DEFAULT (unixepoch()), updated_at INTEGER NOT NULL DEFAULT (unixepoch())
);

CREATE TABLE IF NOT EXISTS reach_overrides (
 id TEXT PRIMARY KEY, subject_type TEXT NOT NULL CHECK(subject_type IN ('user','post','campaign')),
 subject_id TEXT NOT NULL, reach_cap INTEGER CHECK(reach_cap IS NULL OR reach_cap >= 0),
 audience_cap INTEGER CHECK(audience_cap IS NULL OR audience_cap >= 0),
 frequency_cap INTEGER CHECK(frequency_cap IS NULL OR frequency_cap >= 0),
 reason TEXT NOT NULL, created_by TEXT NOT NULL REFERENCES users(id),
 expires_at INTEGER, created_at INTEGER NOT NULL DEFAULT (unixepoch())
);

CREATE TABLE IF NOT EXISTS reach_settings (
 setting_key TEXT PRIMARY KEY, setting_value TEXT NOT NULL, updated_by TEXT REFERENCES users(id),
 updated_at INTEGER NOT NULL DEFAULT (unixepoch())
);

CREATE TABLE IF NOT EXISTS reactions (
 user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE, post_id TEXT NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
 reaction TEXT NOT NULL DEFAULT 'like', created_at INTEGER NOT NULL DEFAULT (unixepoch()), PRIMARY KEY(user_id,post_id)
);

CREATE TABLE IF NOT EXISTS revenue_settings (
 setting_key TEXT PRIMARY KEY, percentage REAL NOT NULL CHECK(percentage >= 0 AND percentage <= 100),
 enabled INTEGER NOT NULL DEFAULT 1 CHECK(enabled IN (0,1)), updated_by TEXT REFERENCES users(id),
 updated_at INTEGER NOT NULL DEFAULT (unixepoch())
);

CREATE TABLE IF NOT EXISTS subscriptions (
 id TEXT PRIMARY KEY, subscriber_id TEXT NOT NULL REFERENCES users(id), creator_id TEXT NOT NULL REFERENCES users(id),
 amount_minor INTEGER NOT NULL CHECK(amount_minor > 0), currency TEXT NOT NULL,
 platform_cut_minor INTEGER NOT NULL CHECK(platform_cut_minor >= 0), creator_share_minor INTEGER NOT NULL CHECK(creator_share_minor >= 0),
 applied_percentage REAL NOT NULL, status TEXT NOT NULL DEFAULT 'active' CHECK(status IN ('active','cancelled','expired','refunded')),
 started_at INTEGER NOT NULL DEFAULT (unixepoch()), expires_at INTEGER, idempotency_key TEXT NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS user_roles (
 user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE, role TEXT NOT NULL CHECK(role IN ('user','creator','moderator','admin','owner')),
 granted_by TEXT REFERENCES users(id), granted_at INTEGER NOT NULL DEFAULT (unixepoch()), PRIMARY KEY(user_id,role)
);

CREATE TABLE IF NOT EXISTS users (
 id TEXT PRIMARY KEY, username TEXT NOT NULL UNIQUE, email TEXT UNIQUE, phone TEXT UNIQUE,
 display_name TEXT NOT NULL, avatar_key TEXT, bio TEXT, account_status TEXT NOT NULL DEFAULT 'active' CHECK(account_status IN ('active','suspended','deleted')),
 created_at INTEGER NOT NULL DEFAULT (unixepoch()), updated_at INTEGER NOT NULL DEFAULT (unixepoch())
);

CREATE TABLE IF NOT EXISTS wallet_ledger (
 id TEXT PRIMARY KEY, user_id TEXT NOT NULL REFERENCES users(id), wallet_type TEXT NOT NULL CHECK(wallet_type IN ('coins','cash')),
 delta INTEGER NOT NULL CHECK(delta <> 0), balance_after INTEGER NOT NULL CHECK(balance_after >= 0),
 entry_type TEXT NOT NULL, reference_type TEXT, reference_id TEXT, idempotency_key TEXT NOT NULL UNIQUE,
 gross_minor INTEGER, platform_cut_minor INTEGER, creator_share_minor INTEGER, gateway_fee_minor INTEGER,
 currency TEXT, applied_percentage REAL, metadata_json TEXT, created_at INTEGER NOT NULL DEFAULT (unixepoch())
);

CREATE TABLE IF NOT EXISTS wallets (
 user_id TEXT PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
 coin_balance INTEGER NOT NULL DEFAULT 0 CHECK(coin_balance >= 0),
 cash_balance_minor INTEGER NOT NULL DEFAULT 0 CHECK(cash_balance_minor >= 0),
 currency TEXT NOT NULL DEFAULT 'NGN', frozen INTEGER NOT NULL DEFAULT 0 CHECK(frozen IN (0,1)),
 updated_at INTEGER NOT NULL DEFAULT (unixepoch())
);

CREATE INDEX IF NOT EXISTS idx_ad_clicks_viewer ON ad_clicks(viewer_id,campaign_id,created_at DESC);

CREATE INDEX IF NOT EXISTS idx_ad_impressions_viewer ON ad_impressions(viewer_id,campaign_id,created_at DESC);

CREATE INDEX IF NOT EXISTS idx_audit_created ON admin_audit_logs(created_at DESC);

CREATE INDEX IF NOT EXISTS idx_campaigns_status ON ad_campaigns(status,starts_at,ends_at);

CREATE INDEX IF NOT EXISTS idx_comments_post ON comments(post_id,created_at);

CREATE INDEX IF NOT EXISTS idx_gifts_creator ON gifts(creator_id,created_at DESC);

CREATE INDEX IF NOT EXISTS idx_messages_conversation ON messages(conversation_id,created_at);

CREATE INDEX IF NOT EXISTS idx_notifications_user ON notifications(user_id,read_at,created_at DESC);

CREATE INDEX IF NOT EXISTS idx_payments_user ON payments(user_id,created_at DESC);

CREATE INDEX IF NOT EXISTS idx_posts_feed ON posts(status,visibility,created_at DESC);

CREATE INDEX IF NOT EXISTS idx_posts_user ON posts(user_id,created_at DESC);

CREATE INDEX IF NOT EXISTS idx_reach_overrides_subject ON reach_overrides(subject_type,subject_id,expires_at);

CREATE INDEX IF NOT EXISTS idx_subscriptions_creator ON subscriptions(creator_id,status,expires_at);

CREATE INDEX IF NOT EXISTS idx_wallet_ledger_user ON wallet_ledger(user_id,created_at DESC);


-- Revenue defaults: platform percentage; creator receives the remainder where applicable.
INSERT OR IGNORE INTO revenue_settings(setting_key,percentage) VALUES
 ('gifts_tips',30),('subscriptions',20),('memberships',20),('boosts_promotions',100),
 ('coin_sales',100),('verification',100),('pay_to_view',20);

-- Price placeholders are zero until the owner configures real prices; checkout must remain disabled.
INSERT OR IGNORE INTO coin_packs(id,coins,price_minor,currency,sort_order) VALUES
 ('pack_100',100,0,'NGN',1),('pack_500',500,0,'NGN',2),('pack_1000',1000,0,'NGN',3),('pack_5000',5000,0,'NGN',4);

INSERT OR IGNORE INTO gift_catalog(id,name,coin_price,icon_key,sort_order) VALUES
 ('gift_rose','Rose',10,'rose',1),('gift_heart','Heart',50,'heart',2),('gift_star','Star',100,'star',3),
 ('gift_crown','Crown',500,'crown',4),('gift_diamond','Diamond',1000,'diamond',5);

INSERT OR IGNORE INTO reach_settings(setting_key,setting_value) VALUES
 ('default_frequency_cap_daily','3'),('feed_ad_interval_posts','6'),
 ('ad_impression_min_visible_percent','50'),('ad_impression_min_visible_ms','1000'),
 ('ad_click_cap_per_user_ad_hour','1'),('ad_min_duration_days','1'),('ad_max_duration_days','30');

INSERT OR IGNORE INTO ad_placements(id,placement_key,feed_interval_posts,frequency_cap_daily)
 VALUES ('placement_feed','feed',6,3);
