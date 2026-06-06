import prisma from '../utils/prisma';

export async function calculateAccountBalance(accountId: string): Promise<number> {
  const transactions = await prisma.transaction.findMany({
    where: { account_id: accountId },
  });

  let balance = 0;
  for (const txn of transactions) {
    if (txn.transaction_type === 'income') {
      balance += txn.amount;
    } else if (txn.transaction_type === 'expense') {
      balance -= txn.amount;
    }
  }

  return balance;
}

export async function updateAccountBalance(accountId: string): Promise<number> {
  const balance = await calculateAccountBalance(accountId);
  await prisma.account.update({
    where: { id: accountId },
    data: { balance },
  });
  return balance;
}
