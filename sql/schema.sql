BEGIN;
CREATE TABLE sites (
 id integer PRIMARY KEY, name text UNIQUE NOT NULL,
 habitat text NOT NULL
);
CREATE TABLE observers (
 id integer PRIMARY KEY, name text NOT NULL
);
CREATE TABLE species (
 id integer PRIMARY KEY, name text UNIQUE NOT NULL,
 protected boolean NOT NULL
);
CREATE TABLE visits (
 id integer PRIMARY KEY, site_id integer NOT NULL REFERENCES sites,
 observer_id integer NOT NULL REFERENCES observers,
 day date NOT NULL, minutes integer NOT NULL CHECK (minutes > 0),
 UNIQUE(site_id, observer_id, day)
);
CREATE TABLE sightings (
 visit_id integer REFERENCES visits,
 species_id integer REFERENCES species,
 birds integer NOT NULL CHECK (birds > 0),
 PRIMARY KEY(visit_id,species_id)
);
INSERT INTO sites VALUES
 (1,'Камышовый мыс','озеро'),(2,'Долина Ини','река'),
 (3,'Южная коса','озеро'),(4,'Берёзовый лог','лес');
INSERT INTO observers VALUES
 (1,'Анна'),(2,'Виктор'),(3,'Олег'),(4,'Дарья');
INSERT INTO species VALUES
 (1,'Кряква',false),(2,'Серый журавль',false),
 (3,'Скопа',true),(4,'Чибис',false),(5,'Кулик-сорока',true);
INSERT INTO visits VALUES
 (1,1,1,'2026-04-02',60),(2,2,2,'2026-04-03',90),
 (3,1,3,'2026-04-10',30),(4,3,1,'2026-05-04',75),
 (5,2,1,'2026-05-09',60),(6,3,2,'2026-05-11',45);
INSERT INTO sightings VALUES
 (1,1,12),(1,4,3),(2,2,7),(2,3,1),(3,1,20),(3,4,4),
 (4,1,5),(4,3,2),(5,2,9),(5,4,3);
COMMIT;
