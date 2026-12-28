using UnityEngine;

public class NaijaCityDriverIK : MonoBehaviour
{
    [Header("Animator")]
    [SerializeField] private Animator characterAnimator;
    [SerializeField] private string drivingBoolParameter = "IsDriving";

    [Header("IK Weights")]
    [SerializeField, Range(0f, 1f)] private float handPositionWeight = 1f;
    [SerializeField, Range(0f, 1f)] private float handRotationWeight = 1f;
    [SerializeField, Range(0f, 1f)] private float footPositionWeight = 0.65f;
    [SerializeField, Range(0f, 1f)] private float footRotationWeight = 0.5f;

    private VehicleSeat activeSeat;
    private int drivingParameterHash;
    private bool hasDrivingParameter;

    private void Awake()
    {
        if (characterAnimator == null)
            characterAnimator = GetComponent<Animator>();

        CacheDrivingParameter();
    }

    private void CacheDrivingParameter()
    {
        hasDrivingParameter = false;

        if (characterAnimator == null ||
            string.IsNullOrWhiteSpace(drivingBoolParameter))
            return;

        drivingParameterHash = Animator.StringToHash(drivingBoolParameter);

        foreach (AnimatorControllerParameter parameter in characterAnimator.parameters)
        {
            if (parameter.nameHash == drivingParameterHash &&
                parameter.type == AnimatorControllerParameterType.Bool)
            {
                hasDrivingParameter = true;
                break;
            }
        }
    }

    public void SetDrivingSeat(VehicleSeat seat)
    {
        activeSeat = seat;

        if (characterAnimator != null && hasDrivingParameter)
            characterAnimator.SetBool(drivingParameterHash, activeSeat != null);
    }

    private void OnAnimatorIK(int layerIndex)
    {
        if (characterAnimator == null ||
            !characterAnimator.isHuman ||
            activeSeat == null)
            return;

        ApplyHandIK(AvatarIKGoal.LeftHand, activeSeat.LeftHandTarget);
        ApplyHandIK(AvatarIKGoal.RightHand, activeSeat.RightHandTarget);
    }

    private void ApplyHandIK(AvatarIKGoal hand, Transform target)
    {
        float positionWeight = target != null ? handPositionWeight : 0f;
        float rotationWeight = target != null ? handRotationWeight : 0f;

        characterAnimator.SetIKPositionWeight(hand, positionWeight);
        characterAnimator.SetIKRotationWeight(hand, rotationWeight);

        if (target == null)
            return;

        characterAnimator.SetIKPosition(hand, target.position);
        characterAnimator.SetIKRotation(hand, target.rotation);
    }
}
