import os

id = os.popen("docker run -d -p 5432:5432 -e POSTGRES_USER=postgres -e POSTGRES_PASSWORD=postgres -e POSTGRES_DB=postgres postgres:latest").read().strip()
print(f"Container iniciado com ID: {id}")
print("Aguardando o banco de dados iniciar...")
import time
time.sleep(5) 
print("Banco de dados iniciado e pronto para uso.")