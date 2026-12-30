#include "NaijaCityPlayerCharacter.h"

#include "GameFramework/CharacterMovementComponent.h"
#include "GameFramework/Controller.h"
#include "Components/InputComponent.h"
#include "Engine/World.h"
#include "DrawDebugHelpers.h"
#include "NaijaCityMissionComponent.h"
#include "NaijaCityMissionInteractionComponent.h"
#include "NaijaCityVehiclePawn.h"
#include "NaijaCityGarageServiceComponent.h"

ANaijaCityPlayerCharacter::ANaijaCityPlayerCharacter()
{
    PrimaryActorTick.bCanEverTick = false;
    GetCharacterMovement()->MaxWalkSpeed = 420.0f;
    GetCharacterMovement()->BrakingDecelerationWalking = 1800.0f;
    bUseControllerRotationYaw = false;
    GetCharacterMovement()->bOrientRotationToMovement = true;
    GetCharacterMovement()->RotationRate = FRotator(0.0f, 540.0f, 0.0f);

    MissionComponent = CreateDefaultSubobject<UNaijaCityMissionComponent>(TEXT("MissionComponent"));
}

void ANaijaCityPlayerCharacter::SetupPlayerInputComponent(UInputComponent* PlayerInputComponent)
{
    Super::SetupPlayerInputComponent(PlayerInputComponent);
    check(PlayerInputComponent);
    PlayerInputComponent->BindAxis("MoveForward", this, &ANaijaCityPlayerCharacter::MoveForward);
    PlayerInputComponent->BindAxis("MoveRight", this, &ANaijaCityPlayerCharacter::MoveRight);
    PlayerInputComponent->BindAxis("Turn", this, &ANaijaCityPlayerCharacter::Turn);
    PlayerInputComponent->BindAxis("LookUp", this, &ANaijaCityPlayerCharacter::LookUp);
    PlayerInputComponent->BindAction("Interact", IE_Pressed, this, &ANaijaCityPlayerCharacter::Interact);
}

bool ANaijaCityPlayerCharacter::TrySpendCash(int64 Amount)
{
    if (Amount < 0 || PlayerCash < Amount) return false;
    PlayerCash -= Amount;
    return true;
}

void ANaijaCityPlayerCharacter::MoveForward(float Value)
{
    if (Controller && !FMath::IsNearlyZero(Value))
    {
        const FRotator YawRotation(0.0f, Controller->GetControlRotation().Yaw, 0.0f);
        AddMovementInput(FRotationMatrix(YawRotation).GetUnitAxis(EAxis::X), Value);
    }
}

void ANaijaCityPlayerCharacter::MoveRight(float Value)
{
    if (Controller && !FMath::IsNearlyZero(Value))
    {
        const FRotator YawRotation(0.0f, Controller->GetControlRotation().Yaw, 0.0f);
        AddMovementInput(FRotationMatrix(YawRotation).GetUnitAxis(EAxis::Y), Value);
    }
}

void ANaijaCityPlayerCharacter::Turn(float Value) { AddControllerYawInput(Value); }
void ANaijaCityPlayerCharacter::LookUp(float Value) { AddControllerPitchInput(Value); }

void ANaijaCityPlayerCharacter::Interact()
{
    if (!Controller || !GetWorld())
    {
        return;
    }

    FVector ViewLocation;
    FRotator ViewRotation;
    Controller->GetPlayerViewPoint(ViewLocation, ViewRotation);

    const FVector TraceEnd = ViewLocation + ViewRotation.Vector() * InteractionTraceDistance;
    FCollisionQueryParams QueryParams(SCENE_QUERY_STAT(NaijaCityInteraction), false, this);
    FHitResult Hit;

    if (!GetWorld()->LineTraceSingleByChannel(
        Hit, ViewLocation, TraceEnd, ECC_Visibility, QueryParams))
    {
        return;
    }

    AActor* HitActor = Hit.GetActor();
    if (!IsValid(HitActor))
    {
        return;
    }

    if (ANaijaCityVehiclePawn* Vehicle = Cast<ANaijaCityVehiclePawn>(HitActor))
    {
        Vehicle->EnterVehicle(this);
        return;
    }

    UNaijaCityGarageServiceComponent* Garage =
        HitActor->FindComponentByClass<UNaijaCityGarageServiceComponent>();

    if (IsValid(Garage))
    {
        int64 RemainingCash = PlayerCash;
        if (Garage->PurchaseRepair(Garage->GetTargetVehicle(), PlayerCash, RemainingCash))
        {
            PlayerCash = RemainingCash;
        }
        return;
    }

    UNaijaCityMissionInteractionComponent* Interaction =
        HitActor->FindComponentByClass<UNaijaCityMissionInteractionComponent>();

    if (IsValid(Interaction))
    {
        Interaction->TryInteract(this);
    }
}
