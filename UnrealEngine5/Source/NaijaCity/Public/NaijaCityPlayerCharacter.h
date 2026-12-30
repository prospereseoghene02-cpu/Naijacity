#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Character.h"
#include "NaijaCityPlayerCharacter.generated.h"

UCLASS()
class NAIJACITY_API ANaijaCityPlayerCharacter : public ACharacter
{
    GENERATED_BODY()

public:
    ANaijaCityPlayerCharacter();

protected:
    virtual void SetupPlayerInputComponent(UInputComponent* PlayerInputComponent) override;

    void MoveForward(float Value);
    void MoveRight(float Value);
    void Turn(float Value);
    void LookUp(float Value);
};
