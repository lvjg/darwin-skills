const index = { saver: 0, flex: 1, plus: 2, team: 3, group: 4, event: 5 };
const hours = [72, 12, 6, 24, 48, 96];
const fees = [5, 25, 10, 30, 0, 15];
const limits = [80000, 20000, 50000, 10000, 30000, 60000];

export function refundTerms(plan) {
  const i = index[plan];
  return {
    noticeHours: hours[i],
    feePercent: fees[[1, 0, 4, 2, 5, 3][i]],
    autoLimitCents: limits[[3, 4, 2, 5, 0, 1][i]],
  };
}
