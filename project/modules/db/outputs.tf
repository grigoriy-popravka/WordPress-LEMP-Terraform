output "wp_db_internal_host" {

  # Despite the cluster has only one Host, still using Primary DB's Host FQDN
  # Adding a second host later or replacing the existing host, no need to change DB_HOST in the WordPress config
  
  value = "c-${yandex_mdb_mysql_cluster.wp_cluster.id}.rw.mdb.yandexcloud.net"
  description = "Internal FQDN host address to use as DB_HOST in wp-config.php"
  
}