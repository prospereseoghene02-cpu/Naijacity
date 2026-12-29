/**
 * Original Naija City opening mission and dialogue sequence.
 */
export class StoryMission {
  constructor({ objectiveElement, walletElement, dialoguePanel, speakerElement, lineElement, continueButton, onToast = () => {} }) {
    Object.assign(this, { objectiveElement, walletElement, dialoguePanel, speakerElement, lineElement, continueButton, onToast });
    this.wallet = 150000;
    this.reward = 25000;
    this.stage = "approach_vehicle";
    this.completed = false;
    this.companionsFollowing = false;
    this.dialogueIndex = -1;
    this.dialogue = [
      { speaker: "KARO", line: "Marina is quiet this evening. We make the handoff, collect our money and get out. No drama." },
      { speaker: "ZEE", line: "You always say no drama. Last time, Bami and I spent half the night waiting for you." },
      { speaker: "BAMI", line: "Both of you, relax. The road is already busy. Let's move before the whole Island locks up." },
      { speaker: "KARO", line: "Fair enough. Stay close on the phone. I'll call when I reach the bridge." }
    ];
    this.renderWallet();
    this.renderObjective();
    this.hideDialogue();
  }
  renderWallet() {
    if (this.walletElement) this.walletElement.textContent = "₦" + this.wallet.toLocaleString("en-NG");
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
  isDialogueOpen() { return this.dialogueIndex >= 0; }
  showDialogueLine() {
    const line = this.dialogue[this.dialogueIndex];
    if (!line) return;
    if (this.speakerElement) this.speakerElement.textContent = line.speaker;
    if (this.lineElement) this.lineElement.textContent = line.line;
    if (this.continueButton) this.continueButton.textContent = this.dialogueIndex === this.dialogue.length - 1 ? "START DRIVE" : "CONTINUE";
    if (this.dialoguePanel) this.dialoguePanel.hidden = false;
  }
  hideDialogue() { if (this.dialoguePanel) this.dialoguePanel.hidden = true; }
  advanceDialogue() {
    if (!this.isDialogueOpen()) return;
    this.dialogueIndex += 1;
    if (this.dialogueIndex >= this.dialogue.length) {
      this.dialogueIndex = -1;
      this.hideDialogue();
      if (this.dialoguePurpose === "opening") {
        this.stage = "drive_to_bridge";
        this.companionsFollowing = true;
        this.renderObjective();
        this.onToast("ZEE AND BAMI WILL FOLLOW YOU ON FOOT");
      } else {
        this.onToast("CONVERSATION FINISHED");
      }
      this.dialoguePurpose = null;
      return;
    }
    this.showDialogueLine();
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
    this.dialoguePurpose = "opening";
    this.companionsFollowing = false;
    this.dialogue = [
      { speaker: "KARO", line: "Marina is quiet this evening. We make the handoff, collect our money and get out. No drama." },
      { speaker: "ZEE", line: "You always say no drama. Last time, Bami and I spent half the night waiting for you." },
      { speaker: "BAMI", line: "Both of you, relax. The road is already busy. Let's move before the whole Island locks up." },
      { speaker: "KARO", line: "Fair enough. Stay close on the phone. I'll call when I reach the bridge." }
    ];
    this.dialogueIndex = 0;
    this.showDialogueLine();
    this.onToast("KARO · ZEE · BAMI");
  }
  startCompanionDialogue(name) {
    if (this.isDialogueOpen() || this.completed) return;
    const conversations = {
      ZEE: [
        { speaker: "ZEE", line: "Karo, before you disappear again, tell me what this Marina job is really about." },
        { speaker: "KARO", line: "A straightforward collection. I will explain more when we are away from here." },
        { speaker: "ZEE", line: "You keep saying that. I am holding you to it." }
      ],
      BAMI: [
        { speaker: "BAMI", line: "Karo! You finally showed up. I checked the route — Marina Road is already getting busy." },
        { speaker: "KARO", line: "Then we should not waste time. Keep your phone close." },
        { speaker: "BAMI", line: "Always. Just make sure this run is worth the trouble." }
      ]
    };
    const lines = conversations[name];
    if (!lines) return;
    this.dialoguePurpose = "companion";
    this.dialogue = lines;
    this.dialogueIndex = 0;
    this.showDialogueLine();
    this.onToast("TALKING TO " + name);
  }
  updateVehicle(x, z) {
    if (this.isDialogueOpen()) return;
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
