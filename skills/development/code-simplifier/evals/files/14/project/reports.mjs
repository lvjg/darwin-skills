export function createReports({ render, sendPreview, publishFile }) {
  const busy = new Set();
  const publishing = new Map();

  function reserve(key) {
    busy.add(key);
    return () => busy.delete(key);
  }

  async function preview(report) {
    const key = JSON.stringify([report.workspace, report.id]);
    if (busy.has(key)) return null;
    const release = reserve(key);
    try {
      const file = await render(report);
      return sendPreview(file);
    } finally {
      release();
    }
  }

  async function publish(report) {
    const key = JSON.stringify([report.workspace, report.id]);
    if (busy.has(key)) return null;
    const revision = BigInt(report.revision);
    if (publishing.get(key) === revision) return null;
    publishing.set(key, revision);
    const release = reserve(key);
    try {
      const file = await render(report);
      return await publishFile(file);
    } finally {
      release();
      publishing.delete(key);
    }
  }

  return { preview, publish };
}
