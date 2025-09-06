import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

export default buildModule("PatientRegistryModule", (m) => {
  const patientRegistry = m.contract("PatientRegistry");
  return { patientRegistry };
});
