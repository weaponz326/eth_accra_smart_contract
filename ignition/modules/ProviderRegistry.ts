import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

export default buildModule("ProviderRegistryModule", (m) => {
  const providerRegistry = m.contract("ProviderRegistry");
  return { providerRegistry };
});
