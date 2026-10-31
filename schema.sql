-- =====================================================================
-- اجرا در Supabase → SQL Editor
-- =====================================================================

-- 1) جدول تنظیمات مشترک (فقط تاخیر ارسال + وضعیت گفتگوی جاری هر ادمین)
create table if not exists settings (
    id                bigint primary key,
    delay_seconds     int default 6,
    pending_actions   jsonb default '{}'::jsonb
);

alter table settings add column if not exists delay_seconds int default 6;
alter table settings add column if not exists pending_actions jsonb default '{}'::jsonb;

insert into settings (id, delay_seconds, pending_actions)
values (1, 6, '{}'::jsonb)
on conflict (id) do nothing;

-- =====================================================================
-- 2) جدول منابع (routes)
-- هر ردیف یعنی: یک ربات با توکن مخصوص خودش، که از یک چت مبدأ به یک چت
-- مقصد فوروارد می‌کند. مود (mode) نشان می‌دهد این منبع زیرمجموعه‌ی کدام
-- دسته است: channel_channel / group_channel / channel_group / group_group
-- =====================================================================
create table if not exists routes (
    id                bigserial primary key,
    mode              text not null check (mode in ('channel_channel', 'group_channel', 'channel_group', 'group_group')),
    token             text not null unique,
    label             text,
    source_chat_id    bigint,
    source_chat_type  text,
    target_chat_id    bigint,
    target_chat_type  text,
    is_active         boolean not null default false,
    created_at        timestamptz not null default now()
);

-- مشاهده‌ی همه‌ی منابع
-- select * from routes order by mode, id;

-- مشاهده‌ی منابع یک دسته‌ی خاص
-- select * from routes where mode = 'channel_channel' order by id;

-- حذف دستی یک منبع (به‌جای دکمه‌ی حذف توی ربات)
-- delete from routes where id = 1;

-- خاموش/روشن کردن دستی یک منبع
-- update settings set delay_seconds = 10 where id = 1;
-- update routes set is_active = false where id = 1;

-- =====================================================================
-- اگر از نسخه‌ی قبلی این پروژه (با جدول worker_bots و ستون‌های
-- source_group_id/target_channel_id در settings) مهاجرت می‌کنی، آن‌ها
-- دیگر توسط main.py استفاده نمی‌شوند و می‌توانی (اختیاری) حذفشان کنی:
-- drop table if exists worker_bots;
-- alter table settings drop column if exists source_group_id;
-- alter table settings drop column if exists target_channel_id;
-- alter table settings drop column if exists source_chat_type;
-- alter table settings drop column if exists target_chat_type;

-- =====================================================================
-- در صورت نیاز به ریست کامل
-- =====================================================================
-- drop table if exists routes;

-- =====================================================================
-- اگر جدول routes را قبلاً (با نسخه‌ی قدیمی‌تر این schema) ساخته‌ای و
-- الان می‌خوای مود «گروه به گروه» (group_group) هم اضافه بشه، این دو
-- خط را یک‌بار در SQL Editor اجرا کن تا constraint به‌روزرسانی شود:
-- alter table routes drop constraint if exists routes_mode_check;
-- alter table routes add constraint routes_mode_check
--     check (mode in ('channel_channel', 'group_channel', 'channel_group', 'group_group'));
