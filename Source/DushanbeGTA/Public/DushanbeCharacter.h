#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Character.h"
#include "DushanbeCharacter.generated.h"

UCLASS()
class DUSHANBEGTA_API ADushanbeCharacter : public ACharacter
{
    GENERATED_BODY()

public:
    ADushanbeCharacter();

protected:
    virtual void BeginPlay() override;
    virtual void SetupPlayerInputComponent(UInputComponent* PlayerInputComponent) override;

private:
    void MoveForward(float Value);
    void MoveRight(float Value);
    void Turn(float Value);
    void LookUp(float Value);

    UPROPERTY(VisibleAnywhere, Category="Camera")
    TObjectPtr<class USpringArmComponent> CameraBoom;

    UPROPERTY(VisibleAnywhere, Category="Camera")
    TObjectPtr<class UCameraComponent> FollowCamera;
};