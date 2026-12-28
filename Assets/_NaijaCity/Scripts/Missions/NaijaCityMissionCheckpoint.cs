using UnityEngine;

[RequireComponent(typeof(Collider))]
public class NaijaCityMissionCheckpoint : MonoBehaviour
{
    [SerializeField] private NaijaCityFirstMission mission;

    private void Awake()
    {
        Collider checkpointCollider = GetComponent<Collider>();
        checkpointCollider.isTrigger = true;
    }

    public void SetMission(NaijaCityFirstMission missionController)
    {
        mission = missionController;
    }

    private void OnTriggerEnter(Collider other)
    {
        if (mission == null || mission.IsCompleted)
            return;

        VehicleController vehicle = other.GetComponentInParent<VehicleController>();

        if (vehicle != null)
            mission.TryComplete(vehicle);
    }
}
