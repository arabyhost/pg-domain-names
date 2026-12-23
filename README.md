# domain_names: domain names in every alphabet, in PostgreSQL

`مثال.com` is `xn--mgbh0fb.com` in DNS. A table of customers, logs or email addresses often holds both forms, and capital
letters, and whole links. This extension brings them to one form, and says what is wrong with a name that is none.

```sql
CREATE EXTENSION domain_names;

SELECT domain_from('https://www.مثال.com/عن-الشركة');   -- مثال.com
SELECT domain_ascii('مثال.com');                        -- xn--mgbh0fb.com
SELECT domain_unicode('xn--mgbh0fb.com');               -- مثال.com
SELECT domain_problem('my shop.com');                   -- " " is not allowed in a name
SELECT domain_arab_country('مثال.السعودية');            -- SA
```

- **Every alphabet:** Punycode both ways, with the letters folded first.
- **Links and email addresses:** `domain_from` finds the domain in what people paste.
- **Indexes:** all functions are immutable, so an index, a generated column and a `CHECK` can use them.
- **The same everywhere:** the answers do not depend on the locale of the database.

The [documentation](doc/domain_names.md) has every function, with examples.

## Install

It is SQL and PL/pgSQL, for PostgreSQL 14 to 19. There is nothing to compile.

```shell
git clone https://github.com/arabyhost/pg-domain-names
cd pg-domain-names
make install   # needs pg_config: the package postgresql-server-dev-18 on Debian and Ubuntu
```

Then `CREATE EXTENSION domain_names;` in the database. It asks for no superuser, only the right to create in the database.

On a database that you rent, where you cannot put files on the server, run `sql/domain_names--1.0.0.sql` as a script instead:
remove the line that begins with `\echo`, and write the name of your schema, `public` for example, in place of `@extschema@`.

## Tests

`make installcheck` runs the examples and 7,000 random names and links. Their answers come from Python, whose Punycode codec
was written apart from this one.

`tools/write_sql.py` writes the tables in the SQL file: capital letters, signs that no name may hold, and the endings of the
Arab countries.

## Who makes this

[ArabyHost](https://arabyhost.com/en/), a web host and domain seller in Cairo. For one name at a time there is a
[Punycode converter](https://arabyhost.com/en/tools/punycode-converter/) in the browser.
The extension is written and tested with the help of an AI assistant. Questions and faults: open an issue here.

MIT License.
