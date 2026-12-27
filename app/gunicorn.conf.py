from prometheus_client import start_http_server

bind = "0.0.0.0:8000"
# Un seul processus : les compteurs Prometheus restent cohérents.
# La montée en charge se fait par le nombre de pods.
workers = 1
threads = 8
worker_tmp_dir = "/dev/shm"
accesslog = "-"
graceful_timeout = 20


def post_worker_init(worker):
    # Métriques sur un port séparé, jamais publié par l'Ingress.
    start_http_server(9000)
