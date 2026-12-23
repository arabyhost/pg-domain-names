\pset format unaligned
CREATE EXTENSION domain_names;
-- The domain in what people write
SELECT domain_from('https://www.Example.com:443/a?b') AS link, domain_from('sales@example.co.uk') AS email,
  domain_from('example.com.') AS dot, domain_from('hello') IS NULL AS nothing;
-- The two ways to write a name
SELECT domain_ascii('مثال.مصر'), domain_unicode('xn--mgbh0fb.xn--wgbh1c') = 'مثال.مصر' AS back;
SELECT domain_ascii('BÜCHER.de') AS german, domain_ascii('例え。JP') AS japanese, domain_ascii('Example.COM') AS plain;
SELECT domain_unicode('xn--zz.com') AS not_punycode, domain_unicode('xn--example-.com') AS nor_this;
-- What is wrong with a name
SELECT name, domain_problem(name) AS problem FROM (VALUES
  ('example.com'), ('مثال.السعودية'), ('_dmarc.example.com'), (''), ('localhost'), ('a..com'), ('.com'), ('my shop.com'), ('-shop.com'),
  ('shop!.com'), ('192.168.1.10'), ('xn--zz.com'), (repeat('a', 64) || '.com'), (repeat('a', 63) || '.com'), (repeat('abcdefghi.', 26) || 'com')
) AS names (name);
SELECT domain_problem(NULL) IS NULL AS no_name;
-- Arab countries
SELECT domain_arab_country('bank.com.eg') AS eg, domain_arab_country('موقع.وزارة-الاتصالات.مصر') AS masr,
  domain_arab_country('XN--MGBH0FB.XN--MGBERP4A5D4AR') AS sa, domain_arab_country('example.com') IS NULL AS com, domain_arab_country('eg') IS NULL AS alone;
SELECT count(*) AS endings, count(DISTINCT country) AS countries, bool_and(domain_ascii(ending) = ascii) AS same, bool_and(domain_unicode(ascii) = ending) AS back
FROM domain_arab_endings();
-- In a table: a generated column, an index and a rule
CREATE TABLE sites (
  address text NOT NULL CHECK (domain_from(address) IS NOT NULL),
  domain text GENERATED ALWAYS AS (domain_ascii(domain_from(address))) STORED
);
CREATE INDEX sites_domain ON sites (domain_ascii(domain_from(address)));
INSERT INTO sites SELECT 'https://shop' || n || '.example.com/' FROM generate_series(1, 5000) AS n;
INSERT INTO sites VALUES ('http://www.مثال.com/عن-الشركة') RETURNING domain;
\set VERBOSITY terse
INSERT INTO sites VALUES ('http://localhost/');
ANALYZE sites;
EXPLAIN (COSTS OFF) SELECT * FROM sites WHERE domain_ascii(domain_from(address)) = 'xn--mgbh0fb.com';
SELECT count(*) FROM sites WHERE domain_ascii(domain_from(address)) = domain_ascii('مثال.com');
-- Thousands of cases, with the answers of Python
CREATE TEMP TABLE cases (what text, written text, expected text);
\copy cases FROM 'test/data/cases.tsv' WITH (ENCODING 'UTF8')
CREATE TEMP VIEW answers AS SELECT *, CASE what
  WHEN 'from' THEN coalesce(domain_from(written), '-')
  WHEN 'ascii' THEN domain_ascii(written)
  WHEN 'unicode' THEN domain_unicode(written)
  WHEN 'country' THEN coalesce(domain_arab_country(written), '-')
END AS got FROM cases;
SELECT count(*) > 6000 AS enough, count(*) FILTER (WHERE what = 'from' AND got <> '-') > 1500 AS domains FROM answers;
SELECT what, written, expected, got FROM answers WHERE got <> expected ORDER BY what, written LIMIT 20;
SELECT count(*) AS lost FROM answers WHERE what = 'from' AND got <> '-' AND domain_unicode(domain_ascii(got)) <> domain_unicode(got);
-- The extension goes away without a trace
DROP TABLE sites;
DROP VIEW answers;
DROP EXTENSION domain_names;
