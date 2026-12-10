ARG OLD_IMAGE
ARG NEW_IMAGE

FROM ${OLD_IMAGE} AS old_site

FROM ${NEW_IMAGE} AS upgraded_site

USER root
WORKDIR /opt/drupal

# Clear the stock site from this build stage only.
RUN find /opt/drupal -mindepth 1 -maxdepth 1 -exec rm -rf -- {} +

# Bring over the existing site's Composer files, modules, themes and code.
COPY --from=old_site /opt/drupal/ /opt/drupal/

# Drupal 11.4 uses the Symfony Runtime Composer plugin.
ENV COMPOSER_ALLOW_SUPERUSER=1

RUN composer config allow-plugins.symfony/runtime true \
    && composer require --no-update \
         'drupal/core-recommended:~11.4.0' \
         'drupal/core-composer-scaffold:~11.4.0' \
         'drupal/core-project-message:~11.4.0' \
    && composer update --no-interaction --prefer-dist \
    && composer check-platform-reqs \
    && composer show drupal/core \
    && vendor/bin/drush --version

# If your new base uses a non-root runtime USER, restore that USER here.