using UnityEngine;

public class NaijaCityFirstMission : MonoBehaviour
{
    [Header("Mission")]
    [SerializeField] private string missionName = "First Drive: Marina Run";
    [SerializeField] private int startingCash = 150000;
    [SerializeField] private int completionReward = 25000;
    [SerializeField] private NaijaCityVehicleInteraction vehicleInteraction;

    private bool completed;
    private int currentCash;

    public string MissionName => missionName;
    public int CurrentCash => currentCash;
    public int CompletionReward => completionReward;
    public bool IsCompleted => completed;

    public string Objective
    {
        get
        {
            if (completed)
                return "MARINA RUN COMPLETE";

            if (vehicleInteraction == null || !vehicleInteraction.IsDriving)
                return "Enter the Gidi Cruiser.";

            return "Drive to the Marina checkpoint.";
        }
    }

    public string StatusMessage
    {
        get
        {
            if (completed)
                return "Mission complete! +₦" + completionReward.ToString("N0");

            return missionName;
        }
    }

    private void Awake()
    {
        currentCash = Mathf.Max(0, startingCash);
    }

    public bool TryComplete(VehicleController vehicle)
    {
        if (completed ||
            vehicle == null ||
            vehicleInteraction == null ||
            !vehicleInteraction.IsDriving ||
            vehicleInteraction.CurrentSeat == null ||
            vehicleInteraction.CurrentSeat.Vehicle != vehicle)
            return false;

        completed = true;
        currentCash += Mathf.Max(0, completionReward);

        Debug.Log(
            missionName + " completed. Reward: ₦" +
            completionReward.ToString("N0") +
            ". Current cash: ₦" + currentCash.ToString("N0"),
            this
        );

        return true;
    }
}
