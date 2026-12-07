--Выбрать дни недели, в которые почтовые отделения работают больше 8 часов.
SELECT den_nedeli
FROM grafik
WHERE (vrem_okon_rab::time - vrem_nac_rab::time) > INTERVAL '8 hours';

--Выбрать отделы почтовых отделений, которые обслуживают только физических лиц и принимают заказные письма.
SELECT *
FROM otdeli
WHERE obs_fis_lic = true AND obs_yur_lic = false;

--Создать таблицу, содержащую данные 1 запроса с указанием времени начала иокончания работы, времени начала и окончания перерывов и данных об отделах.
DROP TABLE IF EXISTS tabli;
SELECT g.kod_pocht_otd,
       g.den_nedeli,
       g.vrem_nac_rab,
       g.vrem_okon_rab,
       g.vrem_nac_per,
       g.vrem_okon_per,
       o.kod_otdela,
       o.nazvanie,
       o.obs_fis_lic,
       o.obs_yur_lic,
       o.fun_otd
INTO tabli
FROM grafik g
JOIN otdeli o ON g.kod_otdela = o.kod_otdela
WHERE (g.vrem_okon_rab::time - g.vrem_nac_rab::time) > INTERVAL '8 hours';

--Добавить в созданную таблицу отделы, названия которых состоят из нескольких слов.
INSERT INTO tabli
       (kod_pocht_otd, den_nedeli, vrem_nac_rab, vrem_okon_rab, vrem_nac_per, vrem_okon_per,
        kod_otdela, nazvanie, obs_fis_lic, obs_yur_lic, fun_otd)
SELECT g.kod_pocht_otd, g.den_nedeli, g.vrem_nac_rab, g.vrem_okon_rab, g.vrem_nac_per, g.vrem_okon_per,
       o.kod_otdela, o.nazvanie, o.obs_fis_lic, o.obs_yur_lic, o.fun_otd
FROM grafik g
JOIN otdeli o ON g.kod_otdela = o.kod_otdela
WHERE o.nazvanie LIKE '% %'
  AND NOT (g.vrem_okon_rab::time - g.vrem_nac_rab::time) > INTERVAL '8 hours';

--В созданной таблице для всех отделов, обслуживающих только юридических лиц,включить опцию обслуживания физических лиц.
UPDATE tabli
SET obs_fis_lic = true
WHERE obs_yur_lic = true AND obs_fis_lic = false;

--Удалить из созданной таблицы все отделы, перерыв в которых меньше получаса
DELETE FROM tabli
WHERE vrem_nac_per IS NOT NULL
  AND vrem_okon_per IS NOT NULL
    AND (vrem_okon_per::time - vrem_nac_per::time) < INTERVAL '30 minutes';

--Посчитать количество отделов, обслуживающих только юридических лиц, и отделов, обслуживающих все категории клиентов в каждый из дней недели.
SELECT g.den_nedeli,
       COUNT(CASE WHEN o.obs_yur_lic = true AND o.obs_fis_lic = false THEN 1 END) AS tolko_yur_lica,
       COUNT(CASE WHEN o.obs_fis_lic = true AND o.obs_yur_lic = true THEN 1 END) AS vse_kategorii
FROM grafik g
JOIN otdeli o ON g.kod_otdela = o.kod_otdela
GROUP BY g.den_nedeli
ORDER BY g.den_nedeli;
