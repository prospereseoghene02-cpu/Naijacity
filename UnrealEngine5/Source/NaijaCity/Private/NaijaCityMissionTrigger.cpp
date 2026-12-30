#include "NaijaCityMissionTrigger.h"

#include "Components/BoxComponent.h"
#include "GameFramework/Pawn.h"
#include "NaijaCityMissionComponent.h"
#include "NaijaCityMissionDefinition.h"
#include "NaijaCityPlayerCharacter.h"

ANaijaCityMissionTrigger::ANaijaCityMissionTrigger()
{
    PrimaryActorTick.bCanEverTick = false;

    TriggerVolume = CreateDefaultSubobject<UBoxComponent>(TEXT("MissionTriggerVolume"));
    SetRootComponent(TriggerVolume);
    TriggerVolume->SetBoxExtent(FVector(180.0f, 180.0f, 120.0f));
    TriggerVolume->SetCollisionEnabled(ECollisionEnabled::QueryOnly);
    TriggerVolume->SetCollisionObjectType(ECC_WorldDynamic);
    TriggerVolume->SetCollisionResponseToAllChannels(ECR_Ignore);
    TriggerVolume->SetCollisionResponseToChannel(ECC_Pawn, ECR_Overlap);
    TriggerVolume->SetGenerateOverlapEvents(true);
}

void ANaijaCityMissionTrigger::BeginPlay()
{
    Super::BeginPlay();
    TriggerVolume->OnComponentBeginOverlap.AddDynamic(
        this, &ANaijaCityMissionTrigger::HandleBeginOverlap);
}

void ANaijaCityMissionTrigger::HandleBeginOverlap(UPrimitiveComponent* OverlappedComponent,
    AActor* OtherActor, UPrimitiveComponent* OtherComponent, int32 OtherBodyIndex,
    bool bFromSweep, const FHitResult& SweepResult)
{
    if (bHasTriggered && bTriggerOnce)
    {
        return;
    }

    if (!IsValid(MissionToStart))
    {
        return;
    }

    ANaijaCityPlayerCharacter* PlayerCharacter = Cast<ANaijaCityPlayerCharacter>(OtherActor);
    if (!PlayerCharacter)
    {
        return;
    }

    UNaijaCityMissionComponent* MissionComponent = PlayerCharacter->GetMissionComponent();
    if (!IsValid(MissionComponent))
    {
        return;
    }

    MissionComponent->StartMission(MissionToStart);
    bHasTriggered = true;
}
