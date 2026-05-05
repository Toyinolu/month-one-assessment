#!/bin/bash
set -e

# Install PostgreSQL via amazon-linux-extras
amazon-linux-extras enable postgresql14
yum clean metadata
yum install -y postgresql postgresql-server postgresql-contrib

# Initialize the database cluster
/usr/bin/postgresql-setup --initdb

PGDATA=/var/lib/pgsql/data

# Allow remote connections from anywhere within the VPC
sed -i "s/^#listen_addresses = 'localhost'/listen_addresses = '*'/" $PGDATA/postgresql.conf

# Trust password auth from VPC range
cat >> $PGDATA/pg_hba.conf <<EOF
host    all             all             ${vpc_cidr}            md5
EOF

systemctl enable postgresql
systemctl start postgresql

# Create application database and user
sudo -u postgres psql <<EOF
CREATE USER ${db_username} WITH PASSWORD '${db_password}';
CREATE DATABASE ${db_name} OWNER ${db_username};
GRANT ALL PRIVILEGES ON DATABASE ${db_name} TO ${db_username};
EOF

# Enable password authentication for SSH from bastion
echo "ec2-user:${ssh_password}" | chpasswd
sed -i 's/^PasswordAuthentication no/PasswordAuthentication yes/' /etc/ssh/sshd_config
sed -i 's/^#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config
systemctl restart sshd
