-- =====================================================================
--  OpenCart 3: страны ЕАЭС и их регионы
--  Полное обновление: выключение стран, переименование, дополнение
--  Актуальность регионов: декабрь 2026 года
-- =====================================================================
--
--  ЧТО ДЕЛАЕТ СКРИПТ
--  1. Оставляет включёнными только страны ЕАЭС:
--     Армения (AM), Беларусь (BY), Казахстан (KZ), Кыргызстан (KG), Россия (RU).
--  2. Переименовывает эти страны на русский.
--  3. Приводит регионы к актуальному списку на русском, коды ставит по ISO 3166-2.
--  4. Добавляет недостающие регионы и выключает упразднённые и дубли.
--
--  ИТОГО АКТИВНЫХ РЕГИОНОВ: AM 11, BY 7, KG 9, KZ 20, RU 83.
--
--  ПРИНЦИПЫ
--  - zone_id существующих регионов не меняется. Адреса клиентов, заказы
--    и гео-зоны остаются привязаны к правильным записям.
--  - Ничего не удаляется. Упразднённые регионы выключаются (status = 0).
--  - Россия: 83 субъекта в международно признанных границах. Крым,
--    Севастополь и другие территории Украины в список России НЕ входят
--    и остаются в Украине.
--
--  ПЕРЕД ЗАПУСКОМ
--  1. Узнайте префикс таблиц:  SHOW TABLES LIKE '%country%';
--     Если он не "oc_", замените "oc_" во всём файле (Ctrl+H).
--  2. zone_id ниже взяты из стандартной базы OpenCart 3. Проверьте,
--     что у вас они совпадают (запрос ниже должен вернуть 87 строк RU
--     с английскими названиями вроде Abakan, Barnaul...):
--       SELECT z.zone_id, c.iso_code_2, z.name FROM oc_zone z
--       JOIN oc_country c USING(country_id)
--       WHERE c.iso_code_2 IN ('AM','BY','KG','KZ','RU')
--       ORDER BY c.iso_code_2, z.zone_id;
--  3. Проверьте, где используются регионы (адреса, заказы, гео-зоны):
--       SELECT z.zone_id, z.name,
--         (SELECT COUNT(*) FROM oc_address a WHERE a.zone_id=z.zone_id) addr,
--         (SELECT COUNT(*) FROM oc_order o WHERE o.shipping_zone_id=z.zone_id
--                                           OR o.payment_zone_id=z.zone_id) ord,
--         (SELECT COUNT(*) FROM oc_zone_to_geo_zone g WHERE g.zone_id=z.zone_id) geo
--       FROM oc_zone z JOIN oc_country c USING(country_id)
--       WHERE c.iso_code_2 IN ('AM','BY','KG','KZ','RU');
--     Если регионы из списка на выключение (шаг 3, блоки «выключаем»)
--     используются, сначала перенесите адреса на актуальные регионы.
--  4. Сделайте полную резервную копию базы. Шаг 0 дополнительно
--     сохраняет копии двух таблиц.
--
--  Скрипт рассчитан на ОДИН запуск. Повторный запуск продублирует
--  добавленные регионы (INSERT).
-- =====================================================================

SET NAMES utf8mb4;

-- ---------------------------------------------------------------------
-- ШАГ 0. Резервные копии таблиц
-- ---------------------------------------------------------------------
CREATE TABLE oc_country_backup_eaeu AS SELECT * FROM oc_country;
CREATE TABLE oc_zone_backup_eaeu    AS SELECT * FROM oc_zone;

-- ---------------------------------------------------------------------
-- ШАГ 1. Оставить включёнными только страны ЕАЭС
-- ---------------------------------------------------------------------
UPDATE oc_country SET status = 0
WHERE iso_code_2 NOT IN ('AM','BY','KG','KZ','RU');

UPDATE oc_country SET status = 1
WHERE iso_code_2 IN ('AM','BY','KG','KZ','RU');

-- Необязательно: выключить регионы всех остальных стран.
-- Если позже включите другую страну, включите и её регионы.
-- UPDATE oc_zone z JOIN oc_country c USING(country_id)
-- SET z.status = 0
-- WHERE c.iso_code_2 NOT IN ('AM','BY','KG','KZ','RU');

-- ---------------------------------------------------------------------
-- ШАГ 2. Названия стран на русском
-- (в OpenCart 3 название одно для всех языков сайта)
-- ---------------------------------------------------------------------
UPDATE oc_country SET name = 'Армения'    WHERE iso_code_2 = 'AM';
UPDATE oc_country SET name = 'Беларусь'   WHERE iso_code_2 = 'BY';
UPDATE oc_country SET name = 'Казахстан'  WHERE iso_code_2 = 'KZ';
UPDATE oc_country SET name = 'Кыргызстан' WHERE iso_code_2 = 'KG';
UPDATE oc_country SET name = 'Россия'     WHERE iso_code_2 = 'RU';

-- ---------------------------------------------------------------------
-- ШАГ 3. Регионы
-- ---------------------------------------------------------------------

-- ===== АРМЕНИЯ: 10 марзов + Ереван =====
UPDATE oc_zone SET name='Арагацотнская область',  code='AG', status=1 WHERE zone_id=180;
UPDATE oc_zone SET name='Араратская область',     code='AR', status=1 WHERE zone_id=181;
UPDATE oc_zone SET name='Армавирская область',    code='AV', status=1 WHERE zone_id=182;
UPDATE oc_zone SET name='Гехаркуникская область', code='GR', status=1 WHERE zone_id=183;
UPDATE oc_zone SET name='Котайкская область',     code='KT', status=1 WHERE zone_id=184;
UPDATE oc_zone SET name='Лорийская область',      code='LO', status=1 WHERE zone_id=185;
UPDATE oc_zone SET name='Ширакская область',      code='SH', status=1 WHERE zone_id=186;
UPDATE oc_zone SET name='Сюникская область',      code='SU', status=1 WHERE zone_id=187;
UPDATE oc_zone SET name='Тавушская область',      code='TV', status=1 WHERE zone_id=188;
UPDATE oc_zone SET name='Вайоцдзорская область',  code='VD', status=1 WHERE zone_id=189;
UPDATE oc_zone SET name='Ереван',                 code='ER', status=1 WHERE zone_id=190;

-- ===== БЕЛАРУСЬ: 6 областей + Минск =====
UPDATE oc_zone SET name='Брестская область',   code='BR', status=1 WHERE zone_id=337;
UPDATE oc_zone SET name='Гомельская область',  code='HO', status=1 WHERE zone_id=338;
UPDATE oc_zone SET name='Минск',               code='HM', status=1 WHERE zone_id=339;
UPDATE oc_zone SET name='Гродненская область', code='HR', status=1 WHERE zone_id=340;
UPDATE oc_zone SET name='Могилёвская область', code='MA', status=1 WHERE zone_id=341;
UPDATE oc_zone SET name='Минская область',     code='MI', status=1 WHERE zone_id=342;
UPDATE oc_zone SET name='Витебская область',   code='VI', status=1 WHERE zone_id=343;

-- ===== КЫРГЫЗСТАН: 7 областей + Бишкек + Ош =====
UPDATE oc_zone SET name='Баткенская область',      code='B',  status=1 WHERE zone_id=1794;
UPDATE oc_zone SET name='Бишкек',                  code='GB', status=1 WHERE zone_id=1793;
UPDATE oc_zone SET name='Чуйская область',         code='C',  status=1 WHERE zone_id=1795;
UPDATE oc_zone SET name='Джалал-Абадская область', code='J',  status=1 WHERE zone_id=1796;
UPDATE oc_zone SET name='Нарынская область',       code='N',  status=1 WHERE zone_id=1797;
UPDATE oc_zone SET name='Ошская область',          code='O',  status=1 WHERE zone_id=1798;
UPDATE oc_zone SET name='Таласская область',       code='T',  status=1 WHERE zone_id=1799;
UPDATE oc_zone SET name='Иссык-Кульская область',  code='Y',  status=1 WHERE zone_id=1800;

-- добавляем: город Ош
INSERT INTO oc_zone (country_id, name, code, status)
  SELECT country_id, 'Ош', 'GO', 1 FROM oc_country WHERE iso_code_2='KG';

-- ===== КАЗАХСТАН: 17 областей + Астана, Алматы, Шымкент =====
UPDATE oc_zone SET name='Алматинская область',            code='19', status=1 WHERE zone_id=1716;
UPDATE oc_zone SET name='Алматы',                         code='75', status=1 WHERE zone_id=1717;
UPDATE oc_zone SET name='Акмолинская область',            code='11', status=1 WHERE zone_id=1718;
UPDATE oc_zone SET name='Актюбинская область',            code='15', status=1 WHERE zone_id=1719;
UPDATE oc_zone SET name='Астана',                         code='71', status=1 WHERE zone_id=1720;
UPDATE oc_zone SET name='Атырауская область',             code='23', status=1 WHERE zone_id=1721;
UPDATE oc_zone SET name='Западно-Казахстанская область',  code='27', status=1 WHERE zone_id=1722;
UPDATE oc_zone SET name='Мангистауская область',          code='47', status=1 WHERE zone_id=1724;
UPDATE oc_zone SET name='Туркестанская область',          code='61', status=1 WHERE zone_id=1725; -- бывш. Южно-Казахстанская
UPDATE oc_zone SET name='Павлодарская область',           code='55', status=1 WHERE zone_id=1726;
UPDATE oc_zone SET name='Карагандинская область',         code='35', status=1 WHERE zone_id=1727;
UPDATE oc_zone SET name='Костанайская область',           code='39', status=1 WHERE zone_id=1728;
UPDATE oc_zone SET name='Кызылординская область',         code='43', status=1 WHERE zone_id=1729;
UPDATE oc_zone SET name='Восточно-Казахстанская область', code='63', status=1 WHERE zone_id=1730;
UPDATE oc_zone SET name='Северо-Казахстанская область',   code='59', status=1 WHERE zone_id=1731;
UPDATE oc_zone SET name='Жамбылская область',             code='31', status=1 WHERE zone_id=1732;

-- выключаем: Байконур (не является отдельной областью)
UPDATE oc_zone SET status=0 WHERE zone_id=1723;

-- добавляем: области, созданные в 2022 году, и Шымкент
-- (официально: «область Абай», «область Жетісу», «область Ұлытау»)
INSERT INTO oc_zone (country_id, name, code, status)
  SELECT country_id, t.n, t.c, 1 FROM oc_country,
  (SELECT 'Абайская область' AS n, '10' AS c UNION ALL
   SELECT 'Жетысуская область', '33' UNION ALL
   SELECT 'Улытауская область', '62' UNION ALL
   SELECT 'Шымкент',            '79') t
  WHERE iso_code_2='KZ';

-- ===== РОССИЯ: 83 субъекта =====
-- В стандартной базе регионы названы по столицам (Abakan = Хакасия и т. п.)
UPDATE oc_zone SET name='Республика Хакасия',                       code='KK',  status=1 WHERE zone_id=2721;
UPDATE oc_zone SET name='Чукотский автономный округ',               code='CHU', status=1 WHERE zone_id=2723;
UPDATE oc_zone SET name='Архангельская область',                    code='ARK', status=1 WHERE zone_id=2724;
UPDATE oc_zone SET name='Астраханская область',                     code='AST', status=1 WHERE zone_id=2725;
UPDATE oc_zone SET name='Алтайский край',                           code='ALT', status=1 WHERE zone_id=2726;
UPDATE oc_zone SET name='Белгородская область',                     code='BEL', status=1 WHERE zone_id=2727;
UPDATE oc_zone SET name='Еврейская автономная область',             code='YEV', status=1 WHERE zone_id=2728;
UPDATE oc_zone SET name='Амурская область',                         code='AMU', status=1 WHERE zone_id=2729;
UPDATE oc_zone SET name='Брянская область',                         code='BRY', status=1 WHERE zone_id=2730;
UPDATE oc_zone SET name='Чувашская Республика',                     code='CU',  status=1 WHERE zone_id=2731;
UPDATE oc_zone SET name='Челябинская область',                      code='CHE', status=1 WHERE zone_id=2732;
UPDATE oc_zone SET name='Карачаево-Черкесская Республика',          code='KC',  status=1 WHERE zone_id=2733;
UPDATE oc_zone SET name='Забайкальский край',                       code='ZAB', status=1 WHERE zone_id=2734;
UPDATE oc_zone SET name='Республика Калмыкия',                      code='KL',  status=1 WHERE zone_id=2736;
UPDATE oc_zone SET name='Республика Алтай',                         code='AL',  status=1 WHERE zone_id=2738;
UPDATE oc_zone SET name='Чеченская Республика',                     code='CE',  status=1 WHERE zone_id=2739;
UPDATE oc_zone SET name='Иркутская область',                        code='IRK', status=1 WHERE zone_id=2740;
UPDATE oc_zone SET name='Ивановская область',                       code='IVA', status=1 WHERE zone_id=2741;
UPDATE oc_zone SET name='Удмуртская Республика',                    code='UD',  status=1 WHERE zone_id=2742;
UPDATE oc_zone SET name='Калининградская область',                  code='KGD', status=1 WHERE zone_id=2743;
UPDATE oc_zone SET name='Калужская область',                        code='KLU', status=1 WHERE zone_id=2744;
UPDATE oc_zone SET name='Республика Татарстан',                     code='TA',  status=1 WHERE zone_id=2746;
UPDATE oc_zone SET name='Кемеровская область — Кузбасс',            code='KEM', status=1 WHERE zone_id=2747;
UPDATE oc_zone SET name='Хабаровский край',                         code='KHA', status=1 WHERE zone_id=2748;
UPDATE oc_zone SET name='Ханты-Мансийский автономный округ — Югра', code='KHM', status=1 WHERE zone_id=2749;
UPDATE oc_zone SET name='Костромская область',                      code='KOS', status=1 WHERE zone_id=2750;
UPDATE oc_zone SET name='Краснодарский край',                       code='KDA', status=1 WHERE zone_id=2751;
UPDATE oc_zone SET name='Красноярский край',                        code='KYA', status=1 WHERE zone_id=2752;
UPDATE oc_zone SET name='Курганская область',                       code='KGN', status=1 WHERE zone_id=2754;
UPDATE oc_zone SET name='Курская область',                          code='KRS', status=1 WHERE zone_id=2755;
UPDATE oc_zone SET name='Республика Тыва',                          code='TY',  status=1 WHERE zone_id=2756;
UPDATE oc_zone SET name='Липецкая область',                         code='LIP', status=1 WHERE zone_id=2757;
UPDATE oc_zone SET name='Магаданская область',                      code='MAG', status=1 WHERE zone_id=2758;
UPDATE oc_zone SET name='Республика Дагестан',                      code='DA',  status=1 WHERE zone_id=2759;
UPDATE oc_zone SET name='Республика Адыгея',                        code='AD',  status=1 WHERE zone_id=2760;
UPDATE oc_zone SET name='Москва',                                   code='MOW', status=1 WHERE zone_id=2761;
UPDATE oc_zone SET name='Мурманская область',                       code='MUR', status=1 WHERE zone_id=2762;
UPDATE oc_zone SET name='Кабардино-Балкарская Республика',          code='KB',  status=1 WHERE zone_id=2763;
UPDATE oc_zone SET name='Ненецкий автономный округ',                code='NEN', status=1 WHERE zone_id=2764;
UPDATE oc_zone SET name='Республика Ингушетия',                     code='IN',  status=1 WHERE zone_id=2765;
UPDATE oc_zone SET name='Нижегородская область',                    code='NIZ', status=1 WHERE zone_id=2766;
UPDATE oc_zone SET name='Новгородская область',                     code='NGR', status=1 WHERE zone_id=2767;
UPDATE oc_zone SET name='Новосибирская область',                    code='NVS', status=1 WHERE zone_id=2768;
UPDATE oc_zone SET name='Омская область',                           code='OMS', status=1 WHERE zone_id=2769;
UPDATE oc_zone SET name='Орловская область',                        code='ORL', status=1 WHERE zone_id=2770;
UPDATE oc_zone SET name='Оренбургская область',                     code='ORE', status=1 WHERE zone_id=2771;
UPDATE oc_zone SET name='Пензенская область',                       code='PNZ', status=1 WHERE zone_id=2773;
UPDATE oc_zone SET name='Пермский край',                            code='PER', status=1 WHERE zone_id=2774;
UPDATE oc_zone SET name='Камчатский край',                          code='KAM', status=1 WHERE zone_id=2775;
UPDATE oc_zone SET name='Республика Карелия',                       code='KR',  status=1 WHERE zone_id=2776;
UPDATE oc_zone SET name='Псковская область',                        code='PSK', status=1 WHERE zone_id=2777;
UPDATE oc_zone SET name='Ростовская область',                       code='ROS', status=1 WHERE zone_id=2778;
UPDATE oc_zone SET name='Рязанская область',                        code='RYA', status=1 WHERE zone_id=2779;
UPDATE oc_zone SET name='Ямало-Ненецкий автономный округ',          code='YAN', status=1 WHERE zone_id=2780;
UPDATE oc_zone SET name='Самарская область',                        code='SAM', status=1 WHERE zone_id=2781;
UPDATE oc_zone SET name='Республика Мордовия',                      code='MO',  status=1 WHERE zone_id=2782;
UPDATE oc_zone SET name='Саратовская область',                      code='SAR', status=1 WHERE zone_id=2783;
UPDATE oc_zone SET name='Смоленская область',                       code='SMO', status=1 WHERE zone_id=2784;
UPDATE oc_zone SET name='Санкт-Петербург',                          code='SPE', status=1 WHERE zone_id=2785;
UPDATE oc_zone SET name='Ставропольский край',                      code='STA', status=1 WHERE zone_id=2786;
UPDATE oc_zone SET name='Республика Коми',                          code='KO',  status=1 WHERE zone_id=2787;
UPDATE oc_zone SET name='Тамбовская область',                       code='TAM', status=1 WHERE zone_id=2788;
UPDATE oc_zone SET name='Томская область',                          code='TOM', status=1 WHERE zone_id=2789;
UPDATE oc_zone SET name='Тульская область',                         code='TUL', status=1 WHERE zone_id=2790;
UPDATE oc_zone SET name='Тверская область',                         code='TVE', status=1 WHERE zone_id=2792;
UPDATE oc_zone SET name='Тюменская область',                        code='TYU', status=1 WHERE zone_id=2793;
UPDATE oc_zone SET name='Республика Башкортостан',                  code='BA',  status=1 WHERE zone_id=2794;
UPDATE oc_zone SET name='Ульяновская область',                      code='ULY', status=1 WHERE zone_id=2795;
UPDATE oc_zone SET name='Республика Бурятия',                       code='BU',  status=1 WHERE zone_id=2796;
UPDATE oc_zone SET name='Республика Северная Осетия — Алания',      code='SE',  status=1 WHERE zone_id=2798;
UPDATE oc_zone SET name='Владимирская область',                     code='VLA', status=1 WHERE zone_id=2799;
UPDATE oc_zone SET name='Приморский край',                          code='PRI', status=1 WHERE zone_id=2800;
UPDATE oc_zone SET name='Волгоградская область',                    code='VGG', status=1 WHERE zone_id=2801;
UPDATE oc_zone SET name='Вологодская область',                      code='VLG', status=1 WHERE zone_id=2802;
UPDATE oc_zone SET name='Воронежская область',                      code='VOR', status=1 WHERE zone_id=2803;
UPDATE oc_zone SET name='Кировская область',                        code='KIR', status=1 WHERE zone_id=2804;
UPDATE oc_zone SET name='Республика Саха (Якутия)',                 code='SA',  status=1 WHERE zone_id=2805;
UPDATE oc_zone SET name='Ярославская область',                      code='YAR', status=1 WHERE zone_id=2806;
UPDATE oc_zone SET name='Свердловская область',                     code='SVE', status=1 WHERE zone_id=2807;
UPDATE oc_zone SET name='Республика Марий Эл',                      code='ME',  status=1 WHERE zone_id=2808;

-- выключаем: автономные округа, упразднённые в 2005–2008 гг., и дубль
--   2722 Агинский Бурятский АО     → вошёл в Забайкальский край
--   2735 Таймырский АО             → вошёл в Красноярский край
--   2745 «Kasnodar»                → дубль Краснодарского края (опечатка)
--   2753 Коми-Пермяцкий АО         → вошёл в Пермский край
--   2772 Корякский АО              → вошёл в Камчатский край
--   2791 Эвенкийский АО            → вошёл в Красноярский край
--   2797 Усть-Ордынский Бурятский АО → вошёл в Иркутскую область
UPDATE oc_zone SET status=0
WHERE zone_id IN (2722, 2735, 2745, 2753, 2772, 2791, 2797);

-- добавляем: субъекты, которых нет в стандартной базе
INSERT INTO oc_zone (country_id, name, code, status)
  SELECT country_id, t.n, t.c, 1 FROM oc_country,
  (SELECT 'Московская область' AS n, 'MOS' AS c UNION ALL
   SELECT 'Ленинградская область', 'LEN' UNION ALL
   SELECT 'Сахалинская область',   'SAK') t
  WHERE iso_code_2='RU';

-- ---------------------------------------------------------------------
-- ШАГ 4. Кэш и проверка
-- ---------------------------------------------------------------------
--  1. Удалите файлы cache.country.* и cache.zone.* в storage/cache/.
--  2. В «Система → Настройки → Магазин → Локализация» проверьте, что
--     страна и регион по умолчанию выбраны из нового списка.
--  3. Если адреса клиентов стояли на «Москве», проверьте, не имелась ли
--     в виду Московская область (раньше её в списке не было).
--  4. Старые заказы не меняются: в них название региона хранится текстом.

-- Проверка: ожидается AM 11, BY 7, KG 9, KZ 20, RU 83
SELECT c.iso_code_2, c.name, COUNT(*) AS active_zones
FROM oc_zone z
JOIN oc_country c USING(country_id)
WHERE z.status = 1 AND c.status = 1
GROUP BY c.iso_code_2, c.name
ORDER BY c.iso_code_2;

-- ---------------------------------------------------------------------
-- ОТКАТ (выполнять только при необходимости, раскомментировав)
-- ---------------------------------------------------------------------
-- DELETE FROM oc_zone WHERE zone_id NOT IN (SELECT zone_id FROM oc_zone_backup_eaeu);
-- UPDATE oc_zone z JOIN oc_zone_backup_eaeu b USING(zone_id)
--   SET z.name=b.name, z.code=b.code, z.status=b.status;
-- UPDATE oc_country c JOIN oc_country_backup_eaeu b USING(country_id)
--   SET c.name=b.name, c.status=b.status;
--
-- Когда всё проверено, резервные таблицы можно удалить:
-- DROP TABLE oc_zone_backup_eaeu;
-- DROP TABLE oc_country_backup_eaeu;

-- ---------------------------------------------------------------------
-- ПРИМЕЧАНИЯ НА БУДУЩЕЕ
-- ---------------------------------------------------------------------
--  - Кыргызстан планирует заменить области аймаками (поэтапно, с пилотом
--    на 2–3 года). Когда реформа дойдёт до областей, список нужно обновить.
--  - В Казахстане готовится новый конституционный закон об
--    административно-территориальном устройстве. Состав областей
--    стоит перепроверять раз в год.
--  - Коды регионов: ISO 3166-2 без префикса страны.
-- =====================================================================
