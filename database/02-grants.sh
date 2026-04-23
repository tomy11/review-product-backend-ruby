#!/bin/bash
# Grant the app user access to the wordpress database
# (MySQL Docker auto-grants MYSQL_USER to MYSQL_DATABASE, but not to wordpress)
mysql -u root -p"${MYSQL_ROOT_PASSWORD}" <<-EOSQL
    GRANT ALL PRIVILEGES ON wordpress.* TO '${MYSQL_USER}'@'%';
    FLUSH PRIVILEGES;
EOSQL
