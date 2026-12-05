// No Split Screen - Online Fullscreen (self-built)
// Shows only the locally controlled player's view in fullscreen during online sessions.
//
// Toggle: quickly tap "Find Other Player" twice (middle mouse / R3-RS).
//   - a single tap or a long hold still does the normal "look at partner" behaviour
//   - two quick taps within 0.45s switch fullscreen <-> normal split screen
//
// Uses the game's own view point system with the lowest priority, so minigames,
// cutscenes and shared cameras still take over automatically.

class UNoSplitScreenCapability : UHazeCapability
{
	default TickGroup = ECapabilityTickGroups::GamePlay;

	AHazePlayerCharacter Player;

	bool bFullscreenEnabled = true;

	// Double-tap detection state (polled, so it does not depend on action-start events
	// being delivered to this capability).
	bool bActionWasHeld = false;
	float PressStartTime = 0.f;
	float LastTapTime = -1000.f;

	UFUNCTION(BlueprintOverride)
	void Setup(FCapabilitySetupParams SetupParams)
	{
		Player = Cast<AHazePlayerCharacter>(Owner);
	}

	UFUNCTION(BlueprintOverride)
	EHazeNetworkActivation ShouldActivate() const
	{
		if (!Network::IsNetworked())
			return EHazeNetworkActivation::DontActivate;

		if (Player == nullptr)
			return EHazeNetworkActivation::DontActivate;

		if (!Player.HasControl())
			return EHazeNetworkActivation::DontActivate;

		return EHazeNetworkActivation::ActivateLocal;
	}

	UFUNCTION(BlueprintOverride)
	EHazeNetworkDeactivation ShouldDeactivate() const
	{
		if (!Network::IsNetworked())
			return EHazeNetworkDeactivation::DeactivateLocal;

		if (Player == nullptr)
			return EHazeNetworkDeactivation::DeactivateLocal;

		if (!Player.HasControl())
			return EHazeNetworkDeactivation::DeactivateLocal;

		return EHazeNetworkDeactivation::DontDeactivate;
	}

	UFUNCTION(BlueprintOverride)
	void OnActivated(FCapabilityActivationParams ActivationParams)
	{
		bActionWasHeld = false;
		LastTapTime = -1000.f;

		if (bFullscreenEnabled)
			ApplyFullscreen();
	}

	UFUNCTION(BlueprintOverride)
	void OnDeactivated(FCapabilityDeactivationParams DeactivationParams)
	{
		bActionWasHeld = false;
		ClearFullscreen();
	}

	UFUNCTION(BlueprintOverride)
	void TickActive(float DeltaTime)
	{
		float Now = Time::GetRealTimeSeconds();
		bool bHeld = IsActioning(ActionNames::FindOtherPlayer);

		if (bHeld && !bActionWasHeld)
		{
			PressStartTime = Now;
		}

		if (!bHeld && bActionWasHeld)
		{
			float HeldFor = Now - PressStartTime;

			// Only short taps count, so holding the button for the normal
			// "look at partner" camera does not toggle anything.
			if (HeldFor <= 0.30f)
			{
				if (Now - LastTapTime <= 0.45f)
				{
					LastTapTime = -1000.f;
					ToggleFullscreen();
				}
				else
				{
					LastTapTime = Now;
				}
			}
			else
			{
				LastTapTime = -1000.f;
			}
		}

		bActionWasHeld = bHeld;
	}

	void ToggleFullscreen()
	{
		bFullscreenEnabled = !bFullscreenEnabled;

		if (bFullscreenEnabled)
		{
			ApplyFullscreen();
			PrintToScreen("NoSplitScreen: ON (fullscreen)", 2.f, FLinearColor::Yellow);
		}
		else
		{
			ClearFullscreen();
			PrintToScreen("NoSplitScreen: OFF (split screen)", 2.f, FLinearColor::Yellow);
		}
	}

	void ApplyFullscreen()
	{
		Player.ApplyViewSizeOverride(this, EHazeViewPointSize::Fullscreen, EHazeViewPointBlendSpeed::Normal, EHazeViewPointPriority::Low);
	}

	void ClearFullscreen()
	{
		Player.ClearViewSizeOverride(this, EHazeViewPointBlendSpeed::Normal);
	}
};
