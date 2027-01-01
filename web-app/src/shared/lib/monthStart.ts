"use client"

import { MAX_START_DAY } from "@/shared/utils/month"
import { localSetting } from "./localSetting"

const setting = localSetting("month_start_day")

export const setMonthStart = (day: number) => setting.set(String(day))

export function useMonthStart(): number {
  const day = Number(setting.use())
  return Number.isInteger(day) && day >= 1 && day <= MAX_START_DAY ? day : 1
}
