import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

export default buildModule("BillingModule", (m) => {
  const providerRegistry = "0x6c6C3984eF46FA62c89f14f747feAc0B55061747";
  const billing = m.contract("Billing", [providerRegistry]);
  return { billing };
});
