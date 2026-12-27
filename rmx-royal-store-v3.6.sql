-- RMX Games 3.6 Royal Store, additive migration; old v3.4 shop and data are preserved.
-- Run only as the project database owner in psql. Safe to rerun, existing prices are preserved.
\set ON_ERROR_STOP on
BEGIN;

DO $check$
BEGIN
  IF to_regclass('public.rmx_wallets') IS NULL THEN
    RAISE EXCEPTION 'RMX wallets must exist before the royal store';
  END IF;
  IF NOT EXISTS (SELECT FROM information_schema.columns
                 WHERE table_schema='public' AND table_name='rmx_wallets'
                 AND column_name='points' AND is_generated='ALWAYS') THEN
    RAISE EXCEPTION 'Expected generated wallet points column';
  END IF;
  IF NOT EXISTS (SELECT FROM information_schema.columns
                 WHERE table_schema='public' AND table_name='rmx_wallets' AND column_name='shop_spent') THEN
    RAISE EXCEPTION 'Expected shop_spent column';
  END IF;
  IF to_regprocedure('public.rmx_is_admin()') IS NULL THEN
    RAISE EXCEPTION 'Expected existing admin verification function';
  END IF;
END;
$check$;

CREATE TABLE IF NOT EXISTS public.rmx_royal_catalog (
  item_id text PRIMARY KEY CHECK (item_id ~ '^[a-z]+_[0-9]{2}$'),
  category text NOT NULL CHECK (category IN ('frame','background','snake','badge','avatar','victory','trail')),
  item_name text NOT NULL CHECK (char_length(item_name) BETWEEN 1 AND 100),
  rarity text NOT NULL CHECK (rarity IN ('common','rare','epic','legendary','royal','exclusive')),
  price integer,
  unlock_method text NOT NULL CHECK (unlock_method IN ('purchase','achievement','tournament','owner')),
  sort_order integer NOT NULL CHECK (sort_order > 0),
  active boolean NOT NULL DEFAULT true,
  CHECK ((unlock_method='purchase' AND price IS NOT NULL AND price > 0)
      OR (unlock_method<>'purchase' AND price IS NULL)),
  UNIQUE (category,sort_order)
);
CREATE TABLE IF NOT EXISTS public.rmx_royal_inventory (
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  item_id text NOT NULL REFERENCES public.rmx_royal_catalog(item_id),
  price_paid integer NOT NULL CHECK (price_paid >= 0),
  obtained_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY(user_id,item_id)
);
CREATE TABLE IF NOT EXISTS public.rmx_royal_equipped (
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  category text NOT NULL CHECK (category IN ('frame','background','snake','badge','avatar','victory','trail')),
  item_id text NOT NULL REFERENCES public.rmx_royal_catalog(item_id),
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY(user_id,category)
);

ALTER TABLE public.rmx_royal_catalog ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.rmx_royal_inventory ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.rmx_royal_equipped ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON public.rmx_royal_catalog, public.rmx_royal_inventory, public.rmx_royal_equipped
  FROM PUBLIC, anon, authenticated;
GRANT SELECT ON public.rmx_royal_catalog, public.rmx_royal_inventory, public.rmx_royal_equipped
  TO authenticated;

DROP POLICY IF EXISTS rmx_royal_catalog_read ON public.rmx_royal_catalog;
CREATE POLICY rmx_royal_catalog_read ON public.rmx_royal_catalog
  FOR SELECT TO authenticated USING (active);
DROP POLICY IF EXISTS rmx_royal_inventory_read ON public.rmx_royal_inventory;
CREATE POLICY rmx_royal_inventory_read ON public.rmx_royal_inventory
  FOR SELECT TO authenticated USING ((SELECT auth.uid())=user_id);
DROP POLICY IF EXISTS rmx_royal_equipped_read ON public.rmx_royal_equipped;
CREATE POLICY rmx_royal_equipped_read ON public.rmx_royal_equipped
  FOR SELECT TO authenticated USING ((SELECT auth.uid())=user_id);

INSERT INTO public.rmx_royal_catalog
 (item_id,category,item_name,rarity,price,unlock_method,sort_order,active)
VALUES
  ('frame_01', 'frame', 'التاج الملكي', 'legendary', 250, 'purchase', 1, true),
  ('frame_02', 'frame', 'الإمبراطور', 'royal', 500, 'purchase', 2, true),
  ('frame_03', 'frame', 'عرش الفراعنة', 'epic', 100, 'purchase', 3, true),
  ('frame_04', 'frame', 'أجنحة الشمس', 'legendary', 250, 'purchase', 4, true),
  ('frame_05', 'frame', 'تاج الملوك', 'royal', 500, 'purchase', 5, true),
  ('frame_06', 'frame', 'الفارس الفضي', 'rare', 50, 'purchase', 6, true),
  ('frame_07', 'frame', 'البلاتيني', 'epic', 100, 'purchase', 7, true),
  ('frame_08', 'frame', 'قمر الفضة', 'rare', 50, 'purchase', 8, true),
  ('frame_09', 'frame', 'فضة الباروك', 'rare', 50, 'purchase', 9, true),
  ('frame_10', 'frame', 'الدرع الفضي', 'epic', 100, 'purchase', 10, true),
  ('frame_11', 'frame', 'تاج الألماس', 'royal', 500, 'purchase', 11, true),
  ('frame_12', 'frame', 'الكريستال النقي', 'legendary', 250, 'purchase', 12, true),
  ('frame_13', 'frame', 'العقد الماسي', 'royal', 500, 'purchase', 13, true),
  ('frame_14', 'frame', 'ملك الجليد', 'legendary', 250, 'purchase', 14, true),
  ('frame_15', 'frame', 'نجوم الألماس', 'royal', 500, 'purchase', 15, true),
  ('frame_16', 'frame', 'عرش الياقوت', 'legendary', 250, 'purchase', 16, true),
  ('frame_17', 'frame', 'الزمرد الإمبراطوري', 'epic', 100, 'purchase', 17, true),
  ('frame_18', 'frame', 'عقيق القصر', 'epic', 100, 'purchase', 18, true),
  ('frame_19', 'frame', 'الجمشت الملكي', 'legendary', 250, 'purchase', 19, true),
  ('frame_20', 'frame', 'تاج اللؤلؤ', 'rare', 50, 'purchase', 20, true),
  ('frame_21', 'frame', 'التنين الذهبي', 'royal', 500, 'purchase', 21, true),
  ('frame_22', 'frame', 'العنقاء', 'legendary', 250, 'purchase', 22, true),
  ('frame_23', 'frame', 'لهب الظلام', 'epic', 100, 'purchase', 23, true),
  ('frame_24', 'frame', 'البرق الأزرق', 'epic', 100, 'purchase', 24, true),
  ('frame_25', 'frame', 'الجناح الأسود', 'legendary', 250, 'purchase', 25, true),
  ('frame_26', 'frame', 'بوابة المجرة', 'royal', 500, 'purchase', 26, true),
  ('frame_27', 'frame', 'كسوف الشمس', 'legendary', 250, 'purchase', 27, true),
  ('frame_28', 'frame', 'سُدُم الكريستال', 'epic', 100, 'purchase', 28, true),
  ('frame_29', 'frame', 'كوكبة النجوم', 'epic', 100, 'purchase', 29, true),
  ('frame_30', 'frame', 'الثقب الأسود', 'royal', 500, 'purchase', 30, true),
  ('background_01', 'background', 'رخام الذهب', 'rare', 50, 'purchase', 1, true),
  ('background_02', 'background', 'قصر الفضة', 'rare', 50, 'purchase', 2, true),
  ('background_03', 'background', 'بريق الماس', 'epic', 100, 'purchase', 3, true),
  ('background_04', 'background', 'المخمل الملكي', 'rare', 50, 'purchase', 4, true),
  ('background_05', 'background', 'مجرة الياقوت', 'epic', 100, 'purchase', 5, true),
  ('background_06', 'background', 'السديم البنفسجي', 'epic', 100, 'purchase', 6, true),
  ('background_07', 'background', 'أفق الكوكب', 'rare', 50, 'purchase', 7, true),
  ('background_08', 'background', 'الشفق الكوني', 'legendary', 250, 'purchase', 8, true),
  ('background_09', 'background', 'النيون الأزرق', 'common', 20, 'purchase', 9, true),
  ('background_10', 'background', 'مدينة النيون', 'rare', 50, 'purchase', 10, true),
  ('background_11', 'background', 'نبض الزمرد', 'common', 20, 'purchase', 11, true),
  ('background_12', 'background', 'شبكة الذهب', 'epic', 100, 'purchase', 12, true),
  ('background_13', 'background', 'شلال الزمرد', 'common', 20, 'purchase', 13, true),
  ('background_14', 'background', 'قمم الثلج', 'rare', 50, 'purchase', 14, true),
  ('background_15', 'background', 'قلب البركان', 'epic', 100, 'purchase', 15, true),
  ('background_16', 'background', 'شاطئ القمر', 'common', 20, 'purchase', 16, true),
  ('background_17', 'background', 'القصر الليلي', 'legendary', 250, 'purchase', 17, true),
  ('background_18', 'background', 'حديقة الورد الأسود', 'rare', 50, 'purchase', 18, true),
  ('background_19', 'background', 'صخور الجمشت', 'epic', 100, 'purchase', 19, true),
  ('background_20', 'background', 'رمال الغروب', 'common', 20, 'purchase', 20, true),
  ('snake_01', 'snake', 'الزمردي', 'common', 20, 'purchase', 1, true),
  ('snake_02', 'snake', 'البايثون الذهبي', 'legendary', 250, 'purchase', 2, true),
  ('snake_03', 'snake', 'الألبينو الأبيض', 'rare', 50, 'purchase', 3, true),
  ('snake_04', 'snake', 'الأوبسيديان الأسود', 'epic', 100, 'purchase', 4, true),
  ('snake_05', 'snake', 'الكوبالت الأزرق', 'rare', 50, 'purchase', 5, true),
  ('snake_06', 'snake', 'لهب القرمزي', 'epic', 100, 'purchase', 6, true),
  ('snake_07', 'snake', 'الأفعى الفضية', 'rare', 50, 'purchase', 7, true),
  ('snake_08', 'snake', 'أفعى الصحراء', 'common', 20, 'purchase', 8, true),
  ('snake_09', 'snake', 'نمر البرتقال', 'epic', 100, 'purchase', 9, true),
  ('snake_10', 'snake', 'أفعى الجمشت', 'legendary', 250, 'purchase', 10, true),
  ('snake_11', 'snake', 'ثعبان الفيروز', 'rare', 50, 'purchase', 11, true),
  ('snake_12', 'snake', 'ملك الخطوط', 'epic', 100, 'purchase', 12, true),
  ('snake_13', 'snake', 'الكوبرا الملكية', 'royal', 500, 'purchase', 13, true),
  ('snake_14', 'snake', 'أوبال قوس قزح', 'legendary', 250, 'purchase', 14, true),
  ('snake_15', 'snake', 'الثعبان البركاني', 'royal', 500, 'purchase', 15, true),
  ('badge_01', 'badge', 'نجمة التميز', 'epic', 100, 'purchase', 1, true),
  ('badge_02', 'badge', 'درع الفضة', 'rare', 50, 'purchase', 2, true),
  ('badge_03', 'badge', 'إكليل البرونز', 'common', 20, 'purchase', 3, true),
  ('badge_04', 'badge', 'جوهرة الزمرد', 'rare', 50, 'purchase', 4, true),
  ('badge_05', 'badge', 'وسام الياقوت', 'epic', 100, 'purchase', 5, true),
  ('badge_06', 'badge', 'شعلة الشجاعة', 'rare', 50, 'purchase', 6, true),
  ('badge_07', 'badge', 'البرق البلاتيني', 'epic', 100, 'purchase', 7, true),
  ('badge_08', 'badge', 'درع التاج', 'legendary', 250, 'purchase', 8, true),
  ('badge_09', 'badge', 'وسام الجمشت', 'epic', 100, 'purchase', 9, true),
  ('badge_10', 'badge', 'كأس البطل', 'exclusive', NULL, 'tournament', 10, true),
  ('badge_11', 'badge', 'الشارة الماسية', 'exclusive', NULL, 'achievement', 11, true),
  ('badge_12', 'badge', 'تاج المالك', 'exclusive', NULL, 'owner', 12, true),
  ('badge_13', 'badge', 'وسام التنين', 'legendary', 250, 'purchase', 13, true),
  ('badge_14', 'badge', 'النجمة الكونية', 'royal', 500, 'purchase', 14, true),
  ('badge_15', 'badge', 'وسام المجد', 'legendary', 250, 'purchase', 15, true),
  ('avatar_01', 'avatar', 'الأسد الذهبي', 'rare', 50, 'purchase', 1, true),
  ('avatar_02', 'avatar', 'الذئب الفضي', 'common', 20, 'purchase', 2, true),
  ('avatar_03', 'avatar', 'التنين الزمردي', 'legendary', 250, 'purchase', 3, true),
  ('avatar_04', 'avatar', 'البومة البيضاء', 'common', 20, 'purchase', 4, true),
  ('avatar_05', 'avatar', 'الفهد الأسود', 'rare', 50, 'purchase', 5, true),
  ('avatar_06', 'avatar', 'عنقاء الياقوت', 'legendary', 250, 'purchase', 6, true),
  ('avatar_07', 'avatar', 'النمر القرمزي', 'epic', 100, 'purchase', 7, true),
  ('avatar_08', 'avatar', 'فهد الثلج', 'rare', 50, 'purchase', 8, true),
  ('avatar_09', 'avatar', 'الصقر الذهبي', 'epic', 100, 'purchase', 9, true),
  ('avatar_10', 'avatar', 'الغراب الليلي', 'common', 20, 'purchase', 10, true),
  ('avatar_11', 'avatar', 'الثعلب', 'common', 20, 'purchase', 11, true),
  ('avatar_12', 'avatar', 'العقاب الآلي', 'epic', 100, 'purchase', 12, true),
  ('avatar_13', 'avatar', 'الفارس الملكي', 'legendary', 250, 'purchase', 13, true),
  ('avatar_14', 'avatar', 'الحارس الإلكتروني', 'rare', 50, 'purchase', 14, true),
  ('avatar_15', 'avatar', 'ساحر الكريستال', 'epic', 100, 'purchase', 15, true),
  ('avatar_16', 'avatar', 'الروبوت البلاتيني', 'rare', 50, 'purchase', 16, true),
  ('avatar_17', 'avatar', 'رائد الفضاء الذهبي', 'epic', 100, 'purchase', 17, true),
  ('avatar_18', 'avatar', 'الشبح القرمزي', 'rare', 50, 'purchase', 18, true),
  ('avatar_19', 'avatar', 'روح الغابة', 'epic', 100, 'purchase', 19, true),
  ('avatar_20', 'avatar', 'حارس القمر', 'legendary', 250, 'purchase', 20, true),
  ('victory_01', 'victory', 'جزيئات الذهب', 'rare', 50, 'purchase', 1, true),
  ('victory_02', 'victory', 'ألعاب الياقوت النارية', 'epic', 100, 'purchase', 2, true),
  ('victory_03', 'victory', 'انفجار الألماس', 'legendary', 250, 'purchase', 3, true),
  ('victory_04', 'victory', 'توهج الزمرد', 'rare', 50, 'purchase', 4, true),
  ('victory_05', 'victory', 'نجوم المجرة', 'epic', 100, 'purchase', 5, true),
  ('victory_06', 'victory', 'شرر اللهب', 'epic', 100, 'purchase', 6, true),
  ('victory_07', 'victory', 'نور الفضة', 'common', 20, 'purchase', 7, true),
  ('victory_08', 'victory', 'قوس الألوان', 'legendary', 250, 'purchase', 8, true),
  ('victory_09', 'victory', 'العاصفة الملكية', 'royal', 500, 'purchase', 9, true),
  ('victory_10', 'victory', 'أمطار اللؤلؤ', 'common', 20, 'purchase', 10, true),
  ('trail_01', 'trail', 'ذيل الذهب', 'rare', 50, 'purchase', 1, true),
  ('trail_02', 'trail', 'نبض الياقوت', 'rare', 50, 'purchase', 2, true),
  ('trail_03', 'trail', 'أثر الألماس', 'legendary', 250, 'purchase', 3, true),
  ('trail_04', 'trail', 'الممر الزمردي', 'common', 20, 'purchase', 4, true),
  ('trail_05', 'trail', 'غبار المجرة', 'epic', 100, 'purchase', 5, true),
  ('trail_06', 'trail', 'مسار الحمم', 'epic', 100, 'purchase', 6, true),
  ('trail_07', 'trail', 'أثر الفضة', 'common', 20, 'purchase', 7, true),
  ('trail_08', 'trail', 'طيف قوس الألوان', 'legendary', 250, 'purchase', 8, true),
  ('trail_09', 'trail', 'المسار الإمبراطوري', 'royal', 500, 'purchase', 9, true),
  ('trail_10', 'trail', 'أثر اللؤلؤ', 'common', 20, 'purchase', 10, true),
  ('avatar_21', 'avatar', 'ملكة الصحراء الذهبية', 'royal', 500, 'purchase', 21, true),
  ('avatar_22', 'avatar', 'ملكة الجليد الماسية', 'legendary', 250, 'purchase', 22, true),
  ('avatar_23', 'avatar', 'أميرة الزمرد', 'epic', 100, 'purchase', 23, true),
  ('avatar_24', 'avatar', 'قائدة الياقوت', 'legendary', 250, 'purchase', 24, true),
  ('avatar_25', 'avatar', 'ساحرة الجمشت', 'epic', 100, 'purchase', 25, true),
  ('avatar_26', 'avatar', 'أميرة الياقوت الأزرق', 'royal', 500, 'purchase', 26, true),
  ('avatar_27', 'avatar', 'قائدة الأوبسيديان', 'legendary', 250, 'purchase', 27, true),
  ('avatar_28', 'avatar', 'رحّالة اللؤلؤ', 'epic', 100, 'purchase', 28, true),
  ('avatar_29', 'avatar', 'طيّارة النيون', 'rare', 50, 'purchase', 29, true),
  ('avatar_30', 'avatar', 'محاربة العنقاء', 'royal', 500, 'purchase', 30, true),
  ('avatar_31', 'avatar', 'حارسة المجرة', 'legendary', 250, 'purchase', 31, true),
  ('avatar_32', 'avatar', 'حارسة القمر الفضي', 'epic', 100, 'purchase', 32, true),
  ('avatar_33', 'avatar', 'سلطان الصحراء الذهبي', 'royal', 500, 'purchase', 33, true),
  ('avatar_34', 'avatar', 'ملك الجليد الفضي', 'legendary', 250, 'purchase', 34, true),
  ('avatar_35', 'avatar', 'فارس الزمرد', 'epic', 100, 'purchase', 35, true),
  ('avatar_36', 'avatar', 'بطل الياقوت القرمزي', 'legendary', 250, 'purchase', 36, true),
  ('avatar_37', 'avatar', 'أمير الجمشت', 'epic', 100, 'purchase', 37, true),
  ('avatar_38', 'avatar', 'ملك المحيط الياقوتي', 'royal', 500, 'purchase', 38, true),
  ('avatar_39', 'avatar', 'حارس الأوبسيديان', 'legendary', 250, 'purchase', 39, true),
  ('avatar_40', 'avatar', 'قائد النجوم البلاتيني', 'epic', 100, 'purchase', 40, true),
  ('avatar_41', 'avatar', 'بطل البرق الأزرق', 'rare', 50, 'purchase', 41, true),
  ('avatar_42', 'avatar', 'أمير اللهب', 'royal', 500, 'purchase', 42, true),
  ('avatar_43', 'avatar', 'رحّالة السديم', 'legendary', 250, 'purchase', 43, true),
  ('avatar_44', 'avatar', 'حارس القمر الجليدي', 'epic', 100, 'purchase', 44, true)
ON CONFLICT (item_id) DO NOTHING;

-- Only Rashad's previously designated owner account, and only after verified MFA.
CREATE OR REPLACE FUNCTION public.rmx_royal_is_owner()
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path=''
AS $body$
  SELECT COALESCE(
     auth.uid()='163f3fe2-4d76-4a61-8cbe-76d3d6019c90'::uuid
     AND public.rmx_is_admin(), false);
$body$;

-- Clients supply item_id and the displayed price only to reject stale prices. The DB decides the price, points, and duplicate detection.
-- A row lock serializes purchases on the same wallet, including the legacy shop.
CREATE OR REPLACE FUNCTION public.rmx_royal_buy(p_item_id text,p_expected_price integer)
RETURNS integer LANGUAGE plpgsql SECURITY DEFINER SET search_path=''
AS $body$
DECLARE
  v_user uuid := auth.uid();
  v_price integer;
  v_balance integer;
BEGIN
  IF v_user IS NULL THEN RAISE EXCEPTION 'Authentication required' USING ERRCODE='42501'; END IF;
  SELECT c.price INTO v_price
    FROM public.rmx_royal_catalog c
    WHERE c.item_id=p_item_id AND c.active AND c.unlock_method='purchase'
    FOR SHARE;
  IF NOT FOUND OR v_price IS NULL OR v_price <= 0 THEN
    RAISE EXCEPTION 'Item unavailable';
  END IF;
  IF p_expected_price IS NULL OR p_expected_price<>v_price THEN
    RAISE EXCEPTION 'Price changed';
  END IF;
  SELECT w.points INTO v_balance
    FROM public.rmx_wallets w WHERE w.user_id=v_user FOR UPDATE;
  IF NOT FOUND OR v_balance IS NULL THEN RAISE EXCEPTION 'Wallet unavailable'; END IF;
  IF EXISTS (SELECT 1 FROM public.rmx_royal_inventory i
             WHERE i.user_id=v_user AND i.item_id=p_item_id) THEN
    RETURN v_balance;
  END IF;
  IF v_balance < v_price THEN RAISE EXCEPTION 'Not enough points'; END IF;
  INSERT INTO public.rmx_royal_inventory(user_id,item_id,price_paid)
    VALUES (v_user,p_item_id,v_price);
  UPDATE public.rmx_wallets w SET shop_spent=w.shop_spent+v_price
    WHERE w.user_id=v_user RETURNING w.points INTO v_balance;
  RETURN v_balance;
END;
$body$;

-- Equipped choices are saved per account, not trusted from local storage.
CREATE OR REPLACE FUNCTION public.rmx_royal_equip(p_category text,p_item_id text)
RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path=''
AS $body$
DECLARE
  v_user uuid := auth.uid();
  v_unlock text;
BEGIN
  IF v_user IS NULL THEN RAISE EXCEPTION 'Authentication required' USING ERRCODE='42501'; END IF;
  IF p_category IS NULL OR p_category NOT IN ('frame','background','snake','badge','avatar','victory','trail') THEN
    RAISE EXCEPTION 'Invalid category';
  END IF;
  IF p_item_id IS NULL THEN
    DELETE FROM public.rmx_royal_equipped e WHERE e.user_id=v_user AND e.category=p_category;
    RETURN true;
  END IF;
  SELECT c.unlock_method INTO v_unlock FROM public.rmx_royal_catalog c
    WHERE c.item_id=p_item_id AND c.category=p_category AND c.active;
  IF NOT FOUND THEN RAISE EXCEPTION 'Item unavailable'; END IF;
  IF v_unlock='owner' THEN
    IF NOT public.rmx_royal_is_owner() THEN RAISE EXCEPTION 'Owner only' USING ERRCODE='42501'; END IF;
  ELSIF NOT EXISTS (SELECT 1 FROM public.rmx_royal_inventory i
                    WHERE i.user_id=v_user AND i.item_id=p_item_id) THEN
    RAISE EXCEPTION 'Item not owned' USING ERRCODE='42501';
  END IF;
  INSERT INTO public.rmx_royal_equipped(user_id,category,item_id)
    VALUES(v_user,p_category,p_item_id)
    ON CONFLICT(user_id,category) DO UPDATE
      SET item_id=EXCLUDED.item_id,updated_at=now();
  RETURN true;
END;
$body$;
REVOKE ALL ON FUNCTION public.rmx_royal_is_owner(),
  public.rmx_royal_buy(text,integer), public.rmx_royal_equip(text,text)
  FROM PUBLIC,anon,authenticated;
GRANT EXECUTE ON FUNCTION public.rmx_royal_is_owner(),
  public.rmx_royal_buy(text,integer), public.rmx_royal_equip(text,text) TO authenticated;

COMMIT;

SELECT category,count(*) AS items FROM public.rmx_royal_catalog
 WHERE active GROUP BY category ORDER BY category;
SELECT count(*) AS total_items FROM public.rmx_royal_catalog WHERE active;
SELECT
 has_function_privilege('authenticated','public.rmx_royal_buy(text,integer)','EXECUTE') AS player_buy,
 has_function_privilege('anon','public.rmx_royal_buy(text,integer)','EXECUTE') AS guest_buy,
 has_table_privilege('authenticated','public.rmx_royal_inventory','INSERT') AS direct_inventory,
 has_table_privilege('authenticated','public.rmx_wallets','UPDATE') AS direct_wallet;
