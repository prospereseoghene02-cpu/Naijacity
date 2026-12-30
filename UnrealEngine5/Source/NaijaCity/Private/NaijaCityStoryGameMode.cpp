#include "NaijaCityStoryGameMode.h"
#include "NaijaCityPlayerCharacter.h"
#include "NaijaCityStoryPlayerController.h"

ANaijaCityStoryGameMode::ANaijaCityStoryGameMode()
{
    DefaultPawnClass = ANaijaCityPlayerCharacter::StaticClass();
    PlayerControllerClass = ANaijaCityStoryPlayerController::StaticClass();
}
