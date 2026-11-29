#include "DushanbeGameMode.h"
#include "DushanbeCharacter.h"

ADushanbeGameMode::ADushanbeGameMode()
{
    DefaultPawnClass = ADushanbeCharacter::StaticClass();
}