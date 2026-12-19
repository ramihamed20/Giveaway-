# Lock-in Giveaway — Live setup

**Public site:** https://ramihamed20.github.io/Giveaway-/

**Admin login:** https://ramihamed20.github.io/Giveaway-/?admin=1

**Dedicated Supabase project:** https://supabase.com/dashboard/project/wnlnubccnfsapplalyvh

The static site is deployed by GitHub Actions on every push to `main`. The new dedicated Supabase database starts with zero entries and draws, **7 prize slots**, and the deployed `contest-api` Edge Function. The old project is untouched. Admin provisioning remains required.

## Updating older deployments (v2)

If your Supabase project was already set up with the previous 6-winner version, run `supabase/migration_v2.sql` in **SQL Editor** and redeploy the Edge Function:

```bash
npx supabase functions deploy contest-api --no-verify-jwt
```

## Admin setup (one-time)

1. Open the Supabase project → **Authentication** → **Users** → **Add user**.
2. Create a user with an **email address you own** and a strong password. Confirm the email from the dashboard if prompted.
3. Copy the generated **User UID**. In SQL Editor execute:

```sql
insert into public.contest_admins(user_id)
values ('REPLACE-WITH-REAL-USER-UID')
on conflict do nothing;
```

4. Log in using the email and password at the **Admin login** link above.

> **ملاحظة:** لا تُفعّل الجوائز تلقائيًا في منصة `lockin.ly` لأن قاعدة بيانات المسابقة منفصلة؛ يمكنك نسخ اسم حساب الفائز من لوحة الإدارة وتفعيل الجائزة له يدويًا.

## الجوائز (7 فائزين)

- اشتراك Lock-in مجاني — **فائزان**
- خصم 75% — **فائز واحد**
- خصم 50% — **فائزان**
- خصم 25% — **فائزان**

**الإجمالي: 7 فائزين.**

## آلية الحفظ والمشاركة ولوحة الإدارة

1. يُدخل المشارك **اسم حسابه في موقع Lock-in** وكودًا خاصًا من **5 أرقام** (يشمل الأصفار في البداية).
2. تُحفظ المشاركة مرة واحدة فقط لكل **اسم حساب Lock-in** (بغض النظر عن حالة الأحرف) ولكل **كود فريد**، ويحصل المشارك على **تذكرة إثبات `LK-...`** للاحتفاظ بها.
3. من لوحة الإدارة (`?admin=1`)، تظهر **بيانات جميع المشاركين المسجّلين** (اسم حساب Lock-in، الكود، وقت التسجيل، وحالة الفوز) مع بحث فوري وزر **تصدير CSV** (متاحة للمسؤول المخوّل فقط).
4. يغلق المسؤول التسجيل ويجري السحب العشوائي في PostgreSQL حتى 7 فائزين (فوز واحد لكل حساب)، ثم يتحقق من الرقم الناقص وتذكرة `LK-...` قبل تسليم الجائزة يدويًا.