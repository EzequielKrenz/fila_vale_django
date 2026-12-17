# Imagem base do Python
FROM python:3.13-slim

# Configuracoes do Python
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

# Diretorio de trabalho
WORKDIR /app

# Instalar dependencias do projeto
COPY requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt \
    && pip install --no-cache-dir gunicorn

# Criar usuario sem privilegios administrativos
RUN groupadd --gid 10001 django \
    && useradd --uid 10001 --gid django --create-home django

# Copiar os arquivos do projeto
COPY --chown=django:django . .

# Criar diretorios necessarios
RUN mkdir -p /data /app/staticfiles \
    && chown -R django:django /data /app/staticfiles

USER django

# Porta interna da aplicacao
EXPOSE 8000

# Executar o Django com Gunicorn
CMD ["gunicorn", "--bind", "0.0.0.0:8000", "--workers", "2", "--timeout", "60", "fila_vale.wsgi:application"]