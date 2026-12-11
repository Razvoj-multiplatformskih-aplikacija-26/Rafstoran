-- migrate:up
CREATE TABLE menu_items (
  id text PRIMARY KEY,
  name text NOT NULL,
  description text NOT NULL,
  category text NOT NULL CHECK (category IN ('starters', 'mains', 'desserts', 'drinks')),
  price_rsd int NOT NULL CHECK (price_rsd > 0),
  position int NOT NULL
);

INSERT INTO menu_items (id, name, description, category, price_rsd, position) VALUES
  ('m-01', 'Proja sa kajmakom', 'Kukuruzna proja, mladi kajmak i ajvar.', 'starters', 420, 1),
  ('m-02', 'Pršuta i sir', 'Njeguška pršuta, zlatiborski sir i masline.', 'starters', 890, 2),
  ('m-03', 'Čorba od pečenog paradajza', 'Paradajz sa roštilja, bosiljak i krutoni.', 'starters', 380, 3),
  ('m-04', 'Karađorđeva šnicla', 'Teleće meso punjeno kajmakom, pomfrit i tartar sos.', 'mains', 1290, 4),
  ('m-05', 'Pastrmka sa žara', 'Rečna pastrmka, blitva i krompir.', 'mains', 1150, 5),
  ('m-06', 'Rižoto sa vrganjima', 'Arborio pirinač, vrganji i parmezan.', 'mains', 980, 6),
  ('m-07', 'Pljeskavica', 'Junetina, lepinja, crni luk i urnebes.', 'mains', 890, 7),
  ('m-08', 'Palačinke sa orasima', 'Dve palačinke, mleveni orasi i med.', 'desserts', 450, 8),
  ('m-09', 'Tufahija', 'Kuvana jabuka punjena orasima, sa šlagom.', 'desserts', 420, 9),
  ('m-10', 'Krempita', 'Lisnato testo i krem od vanile.', 'desserts', 390, 10),
  ('m-11', 'Domaća limunada', 'Limun, nana i med, 0,5 l.', 'drinks', 290, 11),
  ('m-12', 'Kisela voda', 'Prirodna mineralna voda, 0,33 l.', 'drinks', 220, 12),
  ('m-13', 'Domaća kafa', 'Kuvana kafa sa ratlukom.', 'drinks', 180, 13);

-- migrate:down
DROP TABLE menu_items;
