FROM astrocrpublic.azurecr.io/runtime:3.3-2
# Use the latest Astro Runtime image

RUN pip install dbt-snowflake==1.9.4
