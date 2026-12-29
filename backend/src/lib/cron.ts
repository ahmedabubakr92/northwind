import { CronJob } from "cron";
import { getEnv } from "./env.js";

// Every 14 minutes, ping our own health endpoint so Render doesn't sleep
const job = CronJob.from({
  cronTime: "*/14 * * * *",
  onTick: async () => {
    try {
      const url = new URL("/health", getEnv().FRONTEND_URL);
      const res = await fetch(url);
      console.log("Keep-alive ping", res.status);
    } catch (e) {
      console.error("Keep-alive ping failed:", e);
    }
  },
});

export default job;
