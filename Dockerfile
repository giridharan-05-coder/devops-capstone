FROM python:3.12-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install -r requirements.txt

RUN useradd -m appuser && mkdir /data && chown appuser /data

COPY --chown=appuser app.py .

USER appuser

EXPOSE 5000

CMD ["python", "app.py"]
