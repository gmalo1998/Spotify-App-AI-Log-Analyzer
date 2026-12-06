import {
  SecretsManagerClient,
  GetSecretValueCommand,
} from "@aws-sdk/client-secrets-manager";

export const loadSecrets = async () => {
  const secretId = process.env.AWS_SECRETS_MANAGER_SECRET_ID;

  if (!secretId) {
    throw new Error("AWS_SECRETS_MANAGER_SECRET_ID is not configured");
  }

  const client = new SecretsManagerClient({
    region: process.env.AWS_REGION || "us-east-1",
  });

  const response = await client.send(
    new GetSecretValueCommand({
      SecretId: secretId,
    }),
  );

  if (!response.SecretString) {
    throw new Error("SecretString is empty");
  }

  const secrets = JSON.parse(response.SecretString);

  for (const [key, value] of Object.entries(secrets)) {
    process.env[key] = String(value);
  }

  console.log("AWS Secrets Manager credentials loaded successfully");
};
