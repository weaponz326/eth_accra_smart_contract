import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

export default buildModule("SubdomainRegistrarModule", (m) => {
  // Define the constructor arguments
  const ensRegistry = "0x00000000000C2E074eC69A0dFb2997BA6C7d2e1e"; // ENS Registry on Sepolia
  const publicResolver = "0x8FADE66B79cC9f707aB26799354482EB93a5B7dD"
  const nameWrapper = "0x0635513f179D50A207757E05759CbD106d7dFcE8";  // Name Wrapper on Sepolia
  
  // Deploy with constructor arguments
  const subdomainRegistrar = m.contract("SubdomainRegistrar", [
    ensRegistry,
    publicResolver,
    nameWrapper
  ]);

  return { subdomainRegistrar };
});
