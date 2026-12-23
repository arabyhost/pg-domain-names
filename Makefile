EXTENSION = domain_names
DATA = $(wildcard sql/domain_names--*.sql)
DOCS = doc/domain_names.md
REGRESS = domain_names
REGRESS_OPTS = --inputdir=test --encoding=UTF8

PG_CONFIG ?= pg_config
PGXS := $(shell $(PG_CONFIG) --pgxs)
include $(PGXS)
