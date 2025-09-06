import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

export default buildModule("RecordsModule", (m) => {
  const patientRegistry = "0xE29441980fb4e566Ab394640A523032CbB937025";
  const records = m.contract("Records", [patientRegistry]);
  return { records };
});
