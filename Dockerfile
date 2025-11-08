FROM python:3.12-slim

WORKDIR /app

# Copiar arquivos de dependências primeiro (melhor cache)
COPY requirements.txt* ./

# Instalar dependências do sistema e Python
RUN apt-get update && \
    apt-get install -y --no-install-recommends gcc && \
    pip install --no-cache-dir --upgrade pip && \
    pip install -r requirements.txt && \
    apt-get purge -y --auto-remove gcc && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Copiar código da aplicação
COPY . .

# Expor porta da aplicação
EXPOSE 8000

# Comando para rodar a aplicação
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
