import app from './app';
import { scheduleBudgetAlerts } from './jobs/budgetAlertJob';
import dotenv from 'dotenv';

dotenv.config();

const PORT = parseInt(process.env.PORT || '3000', 10);

app.listen(PORT, () => {
  console.log(`FinTrack backend server running on port ${PORT}`);
  console.log(`API base URL: http://localhost:${PORT}/api/v1`);

  // Schedule background jobs
  scheduleBudgetAlerts();
});
