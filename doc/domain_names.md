domain_names 1.0.0
==================

Synopsis
--------

    CREATE EXTENSION domain_names;

    SELECT domain_from('https://www.مثال.com/عن-الشركة');   -- مثال.com
    SELECT domain_ascii('مثال.com');                        -- xn--mgbh0fb.com
    SELECT domain_unicode('xn--mgbh0fb.com');               -- مثال.com
    SELECT domain_problem('my shop.com');                   -- " " is not allowed in a name

Description
-----------

A domain name may be written in Arabic, Chinese, Cyrillic or any other letters. DNS keeps such a name in another form, called
Punycode: `مثال.com` is `xn--mgbh0fb.com` there. A table of customers, logs or email addresses often holds both forms, and
capital letters, and whole links. This extension brings them to one form.

It is written in SQL and PL/pgSQL: nothing to compile and no lookups. The database has to be in UTF-8.

Functions
---------

All of them are `IMMUTABLE` and `PARALLEL SAFE`, so an index, a generated column and a `CHECK` can use them. They do not depend
on the locale of the database.

| Function | Gives |
|---|---|
| `domain_from(text)` | The domain in an address, a link or an email address. `NULL` when there is none |
| `domain_ascii(text)` | The name as DNS keeps it, in small letters |
| `domain_unicode(text)` | The name in its own letters, in small letters |
| `domain_problem(text)` | What is wrong with the name. `NULL` when nothing is |
| `domain_arab_country(text)` | The Arab country whose ending the name has: `SA` for `.sa` and `.السعودية` |
| `domain_arab_endings()` | A table of the endings of the 22 Arab countries |

### domain_from

`https://www.Example.com:443/a?b`, `sales@example.com` and `example.com.` all give `example.com`. A `www.` at the beginning
goes. Other names before the domain stay: `shop.example.com` is not cut to `example.com`, which would need the
[public suffix list](https://publicsuffix.org/) and changes every week. The extension `psl` does that.

### domain_ascii and domain_unicode

Letters are folded first: small letters, and one form for a letter that can be written in two ways. A label that begins with
`xn--` and stands for nothing stays as it is.

### domain_problem

It looks at the letters, the hyphens and the lengths, which DNS counts after the name is in Punycode: 63 for one label and
253 for all. An underscore is allowed, because names such as `_dmarc.example.com` have one. Whether a registry sells the name
is another question: each has its own list of letters.

Examples
--------

One row for each domain, however it was typed:

    CREATE TABLE sites (
      address text NOT NULL CHECK (domain_from(address) IS NOT NULL),
      domain text GENERATED ALWAYS AS (domain_ascii(domain_from(address))) STORED UNIQUE
    );

Which companies do our customers write from?

    SELECT domain_unicode(domain_from(email)) AS domain, count(*)
    FROM customers
    GROUP BY 1 ORDER BY 2 DESC;

Reject a wrong name with a message that helps:

    SELECT name, domain_problem(name) FROM requests WHERE domain_problem(name) IS NOT NULL;

Customers with a domain of an Arab country:

    SELECT e.name AS country, count(*)
    FROM customers AS c JOIN domain_arab_endings() AS e ON e.ascii = substring(domain_ascii(c.domain) FROM '[^.]+$')
    GROUP BY 1;

For one name at a time there is a
[Punycode converter](https://arabyhost.com/en/tools/punycode-converter/) in the browser, with the same rules. The endings come
from [a free file of Arab country domains](https://arabyhost.com/en/arab-domains-api/), which also has their registries.

Upgrading
---------

An index keeps what a function gave when the row was written. When a later version changes a rule, the notes of that version
say so: run `REINDEX` on the indexes that use the function.

Support
-------

Questions and faults: [the issues on GitHub](https://github.com/arabyhost/pg-domain-names/issues).

Author
------

[ArabyHost](https://arabyhost.com/en/), a web host and domain seller in Cairo. The extension is written and tested with the help
of an AI assistant.

Copyright and License
---------------------

MIT License.
