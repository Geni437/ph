# Product

<!-- impeccable:product-schema 1 -->

## Platform

adaptive

One Flutter codebase ships three apps: the **members app** (Android, Play Store), the
**admin app** (Windows desktop for the office and production laptop, plus an Android
build), and the **camera app** (Android phones used as live cameras). The desktop admin
follows Windows desktop expectations: mouse and keyboard, wide windows, dense data. The
members and camera apps follow Android.

## Users

- **Church office / admin team.** Runs the church day to day: members, giving records,
  sermons and uploads, the 24/7 TV channel schedule, Bible-study and Prophetic Seed
  content. Needs to see what needs attention today and act on it quickly.
- **Pastor and leadership.** Read the health of the church at a glance: membership
  growth, giving, and how far services reach. Mostly read, rarely edit.
- **Media / production team.** Run broadcasts. They need to know whether the live
  stream, the 24/7 channel, radio and the self-hosted server are up, what airs next,
  and whether uploads are still processing. On Sundays they produce the service in
  the Studio (phone cameras → laptop mixer → server).
- **Members** (members app): watch live services and the 24/7 channel, read sermons
  and the Bible, follow plans, and give.

The admin dashboard serves all three staff roles at once, in sections each role cares
about. It is not one role's view.

## Product Purpose

Awaken City Church's own broadcasting and church-management platform. Everything is
self-hosted and built in-house: media storage, live streaming, the 24/7 TV channel,
radio, and the phone-camera production studio. No paid third-party streaming services.
Success means staff can run services, content and giving from one place, and members
watch reliably inside the church's own app instead of on Facebook or YouTube.

## Positioning

A church that owns its whole broadcast chain: phones as cameras, a laptop studio, and its
own server fanning out to the members app, Facebook and YouTube. The members app is the
primary place to watch; external platforms are secondary outlets, not destinations.

## Operating Context

- **Desktop admin:** a church office PC or the production laptop; Windows 11, often
  DPI-scaled at 1920x1080, used for long sessions.
- **Studio:** the producer screen in the desktop admin, used live during services and
  under time pressure.
- **Server:** a Windows Server box. It's temporarily on a slow home connection and will
  move to the church network.
- **Shared data:** Supabase holds members, giving, Bible study and live segments; the
  self-hosted server holds media, the TV schedule and streams.

## Capabilities and Constraints

- **Admin modules:** Dashboard, Sermons & Messages (with uploads), Live TV (live
  segments, 24/7 schedule), Studio, Bible Study, Prophetic Seed, Giving, Users,
  Taxonomy, Reports, Settings.
- **Live status sources:** the media server API (health, TV schedule, uploads and
  transcode status, live publish), Supabase `live_tv_segments`, and the mixer engine
  (Studio only).
- **Light theme is the default; dark is opt-in.** Colors must come from the theme's
  colour scheme, never hard-coded dark tokens.
- **Package IDs and signing are fixed.** They never change.
- **Admin access is limited to users with the admin role.**

## Brand Commitments

- Name: **Awaken City Church** (admin: "Awaken City Church Admin").
- Logo: the existing Awaken assets in `assets/branding/`, used as they are (the user
  chose not to redraw them).
- Brand colours: sampled from the logo. Olive green is primary, teal/blue-grey is
  secondary, lime is an accent only, with ivory surfaces and charcoal for dark. The
  tokens are in `lib/core/theming/app_colors.dart`.

## Evidence on Hand

- Real data: members, sermons, giving records and the TV schedule, all from live
  Supabase and the media server.
- No testimonials, attendance numbers or reach statistics exist yet. Don't invent them;
  show real counts or empty states.

## Product Principles

1. **Own the experience:** keep members inside the church's app; external platforms are
   secondary.
2. **Status you can trust:** never show "live" or "healthy" unless the system has
   confirmed it.
3. **Built for the people actually using it:** office staff, leadership and the media
   team each get what they need without hunting through pages.
4. **Calm under pressure:** production and live tools stay clear and predictable during
   a service.
5. **Self-hosted, no paid lock-in:** features use our own server and open-source building
   blocks.
