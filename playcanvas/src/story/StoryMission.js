/**
 * First original Naija City story mission.
 * A small data-driven mission state machine for the Marina-to-Lekki–Ikoyi run.
 * Rewards and objectives are original Naija City gameplay data.
 */
export class StoryMission {
  constructor({ objectiveElement, walletElement, onToast = () => {} }) {
    this.objectiveElement = objectiveElement;
    this.walletElement = walletElement;
    this.onToast = onToast;
    this.wallet = 150000;
    this.reward = 25000;
    this.stage = "approach_vehicle";
    this.completed = false;
    this.renderWallet();
    this.renderObjective();
  }

  renderWallet() {
    if (this.walletElement) {
      this.walletElement.textContent = "₦" + this.wallet.toLocaleString("en-NG");
    }
  }

  renderObjective() {
    if (!this.objectiveElement) return;
    const objectives = {
      approach_vehicle: "Walk to your Gidi Cruiser outside the Marina office.",
      enter_vehicle: "You're beside the Gidi Cruiser. Enter the vehicle to begin the Marina run.",
      drive_to_bridge: "Drive along Marina Road and take the rising access ramp towards the Lekki–Ikoyi Link Bridge.",
      cross_bridge: "Cross the Lekki–Ikoyi Link Bridge and reach the far-shore checkpoint.",
      complete: "Mission complete. The Marina run is finished. Explore Lagos Island or continue driving."
    };
    this.objectiveElement.textContent = objectives[this.stage] || objectives.approach_vehicle;
  }

  updateOnFoot(playerX, playerZ, vehiclePosition) {
    if (this.stage !== "approach_vehicle" && this.stage !== "enter_vehicle") return;
    const distance = Math.hypot(playerX - vehiclePosition.x, playerZ - vehiclePosition.z);
    if (distance <= 7.5 && this.stage === "approach_vehicle") {
      this.stage = "enter_vehicle";
      this.renderObjective();
      this.onToast("GIDI CRUISER LOCATED");
    } else if (distance > 8.5 && this.stage === "enter_vehicle") {
      this.stage = "approach_vehicle";
      this.renderObjective();
    }
  }

  onEnterVehicle() {
    if (this.stage !== "approach_vehicle" && this.stage !== "enter_vehicle") return;
    this.stage = "drive_to_bridge";
    this.renderObjective();
    this.onToast("MISSION STARTED: MARINA FIRST RUN");
  }

  updateVehicle(x, z) {
    if (this.stage === "drive_to_bridge" && z > 72) {
      this.stage = "cross_bridge";
      this.renderObjective();
      this.onToast("LEKKI–IKOYI BRIDGE CROSSING");
    }
    if (this.stage === "cross_bridge" && Math.hypot(x - 72, z - 101) < 12) {
      this.stage = "complete";
      this.completed = true;
      this.wallet += this.reward;
      this.renderWallet();
      this.renderObjective();
      this.onToast("MISSION COMPLETE · +₦" + this.reward.toLocaleString("en-NG"));
    }
  }
}
