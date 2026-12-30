#include "NaijaCityStoryGameMode.h"
#include "NaijaCityPlayerCharacter.h"

ANaijaCityStoryGameMode::ANaijaCityStoryGameMode()
{
    DefaultPawnClass = ANaijaCityPlayerCharacter::StaticClass();
}
