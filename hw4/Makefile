.PHONY: deps seed run test docs build lint fix clean

deps:
	dbt deps

seed:
	dbt seed

run:
	dbt run

test:
	dbt test

docs:
	dbt docs generate

serve:
	dbt docs serve

build:
	dbt deps && dbt seed && dbt build

lint:
	sqlfluff lint models macros tests

fix:
	sqlfluff fix models macros tests

clean:
	dbt clean
