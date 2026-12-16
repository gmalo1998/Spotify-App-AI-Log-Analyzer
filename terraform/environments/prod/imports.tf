
import {
  to = module.secrets_manager.aws_secretsmanager_secret.this["spotify/backend/prod"]
  id = "spotify/backend/prod"
}

import {
  to = module.secrets_manager.aws_secretsmanager_secret.this["spotify/frontend/prod"]
  id = "spotify/frontend/prod"
}
