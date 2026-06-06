import cron from 'node-cron';
import prisma from '../utils/prisma';
import { sendPushNotification } from '../utils/firebase';

export function scheduleBudgetAlerts(): void {
  // Run every day at midnight
  cron.schedule('0 0 * * *', async () => {
    console.log('Running budget alert check...');

    try {
      const activeBudgets = await prisma.budget.findMany({
        where: { is_active: true },
        include: {
          user: {
            select: { push_token: true },
          },
        },
      });

      for (const budget of activeBudgets) {
        const percentage = Math.round((budget.spent_amount / budget.amount_limit) * 100);

        if (budget.spent_amount >= (budget.amount_limit * budget.alert_threshold / 100)) {
          if (budget.user.push_token) {
            await sendPushNotification(
              budget.user.push_token,
              'Budget Alert',
              `Your ${budget.budget_name} budget has reached ${percentage}% of the limit`,
              { type: 'budget_alert', budget_id: budget.id }
            );
            console.log(`Budget alert sent for: ${budget.budget_name} (${percentage}%)`);
          }
        }
      }

      console.log('Budget alert check completed.');
    } catch (error) {
      console.error('Budget alert job error:', error);
    }
  });

  console.log('Budget alert cron job scheduled (runs daily at midnight)');
}
