FROM astrocrpublic.azurecr.io/runtime:3.2-5
# Use the latest Astro Runtime image

RUN pip install dbt-snowflake==1.9.4
