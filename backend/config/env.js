try {
  process.loadEnvFile?.();
} catch {
  // .env is optional when environment variables are provided by the host
}

export const PORT = Number(process.env.PORT || 8080);
export const NODE_ENV = process.env.NODE_ENV || 'development';
