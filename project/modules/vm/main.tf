data "yandex_compute_image" "ubuntu" {
  family = "ubuntu-2204-lts"
}


resource "yandex_compute_instance" "wp_vm" {
  name = "wp-vm-popravka-${var.env}"
  platform_id = "standard-v3"
  resources {
    cores  = var.cores
    memory = var.memory
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.id
    }
  }

  network_interface {
    subnet_id = var.subnet_id
	# Dynamic public IPv4 address to the VM's private IP at the hypervisor/network layer (1:1 NAT). Allows Inbound and Outbound traffic. The public IP is ephemeral.
    nat       = true                  
    security_group_ids = [var.sg_id]
  }
  
   metadata = {
    # Creates "ubuntu" user and passes the public SSH key from your local machine's (location specified in the variable). Remote connection to the VM with the private key.
    ssh-keys = "ubuntu:${trimspace(file(var.ssh_public_key_path))}"
    user-data = <<-EOF
      #cloud-config
      package_update: true
	  # Packages installation on the first boot
      packages:
        - nginx
        - php-fpm
        - php-mysql
      write_files:
	    # Creating the WorldPress site NGINX config
        - path: /etc/nginx/sites-available/wordpress
          content: |
            server {
                listen 80 default_server;
                
                root /var/www/wordpress;
                index index.php;
                
				# Combined with default_server, it accepts requests arriving by raw IP address or any domain name
                server_name _;
                
                location / {
                  try_files $uri $uri/ =404;
                }
                
                error_page 404 /404.html;
                error_page 500 502 503 504 /50x.html;
                location = /50x.html {
                  root /usr/share/nginx/html;
                }
                
				# Intercepts any URI ending in .php and forwards it to PHP-FPM using the FastCGI protocol
                location ~ \.php$ {
                  try_files $uri =404;
                  fastcgi_split_path_info ^(.+\.php)(/.+)$;
                  fastcgi_pass unix:/var/run/php/php8.1-fpm.sock;
                  fastcgi_index index.php;
                  fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
                  include fastcgi_params;
                }
            }
        
		# Writing the main configuration file for WordPress to /tmp/ . Later in runcmd it will be moved  to /var/www/wordpress 
        - path: /tmp/wp-config.php
          content: |
            <?php
            define( 'DB_NAME', '${var.db_name}' );
            define( 'DB_USER', '${var.db_user}' );
            define( 'DB_PASSWORD', '${var.db_password}' );  # !!! The password will be in plaintext in the VM's metadata and in Terraform state. In PROD Secrets would be used 
            define( 'DB_HOST', '${var.db_host}' );
            define( 'DB_CHARSET', 'utf8mb4' );
            define( 'DB_COLLATE', '' );

            /** Enable SSL connection which Yandex Managed MySQL requires by default */
            define( 'MYSQL_CLIENT_FLAGS', MYSQLI_CLIENT_SSL );

            /** Database Table Prefix */
            $table_prefix = 'wp_';

            /** WordPress Localized Language */
            define( 'WPLANG', '' );

            /** For developers: WordPress debugging mode */
            define( 'WP_DEBUG', false );

            /** Absolute path to the WordPress directory */
            if ( ! defined( 'ABSPATH' ) ) {
                define( 'ABSPATH', __DIR__ . '/' );
            }

            /** Sets up WordPress vars and included files */
            require_once ABSPATH . 'wp-settings.php';
			
      # Runs as root in the final stage of cloud-init
      runcmd:
        - mkdir -p /var/www/wordpress
        - wget https://wordpress.org/latest.tar.gz -O /tmp/latest.tar.gz
        - tar -xvzf /tmp/latest.tar.gz -C /var/www/wordpress --strip-components=1
        - mv /tmp/wp-config.php /var/www/wordpress/wp-config.php
        - chown -R www-data:www-data /var/www/wordpress
        - chmod -R 755 /var/www/wordpress
        - chmod 640 /var/www/wordpress/wp-config.php # only root and the www-data group can read the file (see DB password)
        - ln -sf /etc/nginx/sites-available/wordpress /etc/nginx/sites-enabled/
        - rm -f /etc/nginx/sites-enabled/default # Removing default_server definitions
        - systemctl restart nginx.service
        - systemctl restart php8.1-fpm.service
    EOF

}
  
}