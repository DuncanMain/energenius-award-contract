import { network } from "hardhat";

async function main() {
  const { ethers } = await network.connect();

  const TREASURY = "0x8a570295CBBac99D88b83A32A5102beaFB80ebb1";
  const initialSupply = 100000n * 10n ** 18n;

  const token = await ethers.deployContract("ENcoin", [
    "ENcoin",
    "ENC",
    TREASURY,
    initialSupply,
  ]);

  await token.waitForDeployment();

  console.log("ENcoin deployed to:", await token.getAddress());
  console.log("Treasury / Owner:", TREASURY);
}

main().catch((err) => {
  console.error(err);
  process.exitCode = 1;
});




