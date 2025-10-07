import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

const CertificateModule = buildModule("CertificateModule", (m) => {
  // Nếu 2 contract không có constructor
  const certificateSBT = m.contract("CertificateSBT");
  const creativeAsset4907 = m.contract("CreativeAsset4907");

  return { certificateSBT, creativeAsset4907 };
});

export default CertificateModule;
