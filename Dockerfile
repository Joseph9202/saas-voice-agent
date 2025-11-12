FROM n8nio/n8n:latest

# Set environment variables
ENV N8N_PORT=8080
ENV N8N_PROTOCOL=https
ENV WEBHOOK_URL=https://your-cloud-run-url.run.app/

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget --quiet --tries=1 --spider http://localhost:8080/healthz || exit 1

# Expose port
EXPOSE 8080

# Start n8n
CMD ["n8n"]
