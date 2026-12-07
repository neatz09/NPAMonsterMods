class Tab_RandomConfigPage extends UT2K4TabPanel;

var Automated moComboBox ChangeWhatCombo;
var Automated moFloatEdit ProbabilityEdit,MinFctEdit,MaxFctEdit,MinAddPtsEdit,MaxAddPtsEdit,ScoreProbabilityEdit,ScoreMinFctEdit,ScoreMaxFctEdit,BalancedScaleEdit;
var Automated moNumericEdit MinNAEdit,MaxNAEdit;
var Automated moCheckBox AllowChangeCheckBox,BalancedCheckBox,ScoreCalculatedCheckBox,ScoreRandomizedCheckBox,ScoreAdditiveCheckBox;
var Automated GUILabel DialogText,ScoreText;

var bool AllowChange;
var float ChangeProbability;
var float MinFct;
var float MaxFct;
var int MinNA;
var int MaxNA;
var float MinAddPts;
var float MaxAddPts;
var float BalancedScale;

var int previous_attribute;

function InitComponent(GUIController MyController, GUIComponent MyOwner)
{

  Super.InitComponent(MyController, MyOwner);

  ChangeWhatCombo.AddItem("Size");
  ChangeWhatCombo.AddItem("Health");
  ChangeWhatCombo.AddItem("Speed - Ground");
  ChangeWhatCombo.AddItem("Speed - Air");
  ChangeWhatCombo.AddItem("Speed - Water");
  ChangeWhatCombo.AddItem("Damage");

  previous_attribute=-1;
  ChangeWhatChanged(none);

  BalancedCheckBox.Checked(class'MMRandomConfig'.default.bBalanced);

  ScoreCalculatedCheckBox.Checked(class'MMRandomConfig'.default.ScoreCalculated);
  ScoreRandomizedCheckBox.Checked(class'MMRandomConfig'.default.ScoreRandomized);
  ScoreAdditiveCheckBox.Checked(class'MMRandomConfig'.default.ScoreAdditive);
  ScoreProbabilityEdit.SetValue(class'MMRandomConfig'.default.ScoreChangeProbability);
  ScoreMinFctEdit.SetValue(class'MMRandomConfig'.default.ScoreChangeMinFct);
  ScoreMaxFctEdit.SetValue(class'MMRandomConfig'.default.ScoreChangeMaxFct);

  AllowChangeOnChange(none);
  AvailableScoringOptions();
}

function SaveRMCconfig()
{
  SaveAttribute();

  class'MMRandomConfig'.default.bBalanced=BalancedCheckBox.IsChecked();

  class'MMRandomConfig'.default.ScoreCalculated=ScoreCalculatedCheckBox.IsChecked();
  class'MMRandomConfig'.default.ScoreRandomized=ScoreRandomizedCheckBox.IsChecked();
  class'MMRandomConfig'.default.ScoreAdditive=ScoreAdditiveCheckBox.IsChecked();
  class'MMRandomConfig'.default.ScoreChangeProbability=ScoreProbabilityEdit.GetValue();
  class'MMRandomConfig'.default.ScoreChangeMinFct=ScoreMinFctEdit.GetValue();
  class'MMRandomConfig'.default.ScoreChangeMaxFct=ScoreMaxFctEdit.GetValue();

  class'MMRandomConfig'.static.staticsaveconfig();
}

function ChangeWhatChanged(GUIComponent Sender)
{
  LoadAttribute();
  AllowChangeOnChange(none);
}

function SaveAttribute()
{
  AllowChange=AllowChangeCheckBox.IsChecked();
  ChangeProbability=ProbabilityEdit.GetValue();
  MinFct=MinFctEdit.GetValue();
  MaxFct=MaxFctEdit.GetValue();
  MinNA=MinNAEdit.GetValue();
  MaxNA=MaxNAEdit.GetValue();
  MinAddPts=MinAddPtsEdit.GetValue();
  MaxAddPts=MaxAddPtsEdit.GetValue();
  BalancedScale=BalancedScaleEdit.GetValue();

  switch( previous_attribute )
    {
      case -1 :
        break;
      case 0 :
        class'MMRandomConfig'.default.ChangeSizeAllow=AllowChange;
        class'MMRandomConfig'.default.ChangeSizeProbability=ChangeProbability;
        class'MMRandomConfig'.default.ChangeSizeMinFct=MinFct;
        class'MMRandomConfig'.default.ChangeSizeMaxFct=MaxFct;
        class'MMRandomConfig'.default.ChangeSizeMinNA=MinNA;
        class'MMRandomConfig'.default.ChangeSizeMaxNA=MaxNA;
        class'MMRandomConfig'.default.ChangeSizeMinAddPts=MinAddPts;
        class'MMRandomConfig'.default.ChangeSizeMaxAddPts=MaxAddPts;
        break;
      case 1 :
        class'MMRandomConfig'.default.ChangeHealthAllow=AllowChange;
        class'MMRandomConfig'.default.ChangeHealthProbability=ChangeProbability;
        class'MMRandomConfig'.default.ChangeHealthMinFct=MinFct;
        class'MMRandomConfig'.default.ChangeHealthMaxFct=MaxFct;
        class'MMRandomConfig'.default.ChangeHealthMinNA=MinNA;
        class'MMRandomConfig'.default.ChangeHealthMaxNA=MaxNA;
        class'MMRandomConfig'.default.ChangeHealthMinAddPts=MinAddPts;
        class'MMRandomConfig'.default.ChangeHealthMaxAddPts=MaxAddPts;
        class'MMRandomConfig'.default.BalancedHealthScale=BalancedScale;
        break;
      case 2 :
        class'MMRandomConfig'.default.ChangeSpeedGroundAllow=AllowChange;
        class'MMRandomConfig'.default.ChangeSpeedGroundProbability=ChangeProbability;
        class'MMRandomConfig'.default.ChangeSpeedGroundMinFct=MinFct;
        class'MMRandomConfig'.default.ChangeSpeedGroundMaxFct=MaxFct;
        class'MMRandomConfig'.default.ChangeSpeedGroundMinNA=MinNA;
        class'MMRandomConfig'.default.ChangeSpeedGroundMaxNA=MaxNA;
        class'MMRandomConfig'.default.ChangeSpeedGroundMinAddPts=MinAddPts;
        class'MMRandomConfig'.default.ChangeSpeedGroundMaxAddPts=MaxAddPts;
        class'MMRandomConfig'.default.BalancedGroundSpeedScale=BalancedScale;
        break;
      case 3 :
        class'MMRandomConfig'.default.ChangeSpeedAirAllow=AllowChange;
        class'MMRandomConfig'.default.ChangeSpeedAirProbability=ChangeProbability;
        class'MMRandomConfig'.default.ChangeSpeedAirMinFct=MinFct;
        class'MMRandomConfig'.default.ChangeSpeedAirMaxFct=MaxFct;
        class'MMRandomConfig'.default.ChangeSpeedAirMinNA=MinNA;
        class'MMRandomConfig'.default.ChangeSpeedAirMaxNA=MaxNA;
        class'MMRandomConfig'.default.ChangeSpeedAirMinAddPts=MinAddPts;
        class'MMRandomConfig'.default.ChangeSpeedAirMaxAddPts=MaxAddPts;
        class'MMRandomConfig'.default.BalancedAirSpeedScale=BalancedScale;
        break;
      case 4 :
        class'MMRandomConfig'.default.ChangeSpeedWaterAllow=AllowChange;
        class'MMRandomConfig'.default.ChangeSpeedWaterProbability=ChangeProbability;
        class'MMRandomConfig'.default.ChangeSpeedWaterMinFct=MinFct;
        class'MMRandomConfig'.default.ChangeSpeedWaterMaxFct=MaxFct;
        class'MMRandomConfig'.default.ChangeSpeedWaterMinNA=MinNA;
        class'MMRandomConfig'.default.ChangeSpeedWaterMaxNA=MaxNA;
        class'MMRandomConfig'.default.ChangeSpeedWaterMinAddPts=MinAddPts;
        class'MMRandomConfig'.default.ChangeSpeedWaterMaxAddPts=MaxAddPts;
        class'MMRandomConfig'.default.BalancedWaterSpeedScale=BalancedScale;
        break;
      case 5 :
        class'MMRandomConfig'.default.ChangeDamageAllow=AllowChange;
        class'MMRandomConfig'.default.ChangeDamageProbability=ChangeProbability;
        class'MMRandomConfig'.default.ChangeDamageMinFct=MinFct;
        class'MMRandomConfig'.default.ChangeDamageMaxFct=MaxFct;
        class'MMRandomConfig'.default.ChangeDamageMinAddPts=MinAddPts;
        class'MMRandomConfig'.default.ChangeDamageMaxAddPts=MaxAddPts;
        class'MMRandomConfig'.default.BalancedDamageScale=BalancedScale;
        break;
   }
}

function LoadAttribute()
{
  SaveAttribute();

  switch( ChangeWhatCombo.GetIndex() )
    {
      case 0 :
        AllowChange=class'MMRandomConfig'.default.ChangeSizeAllow;
        ChangeProbability=class'MMRandomConfig'.default.ChangeSizeProbability;
        MinFct=class'MMRandomConfig'.default.ChangeSizeMinFct;
        MaxFct=class'MMRandomConfig'.default.ChangeSizeMaxFct;
        MinNA=class'MMRandomConfig'.default.ChangeSizeMinNA;
        MaxNA=class'MMRandomConfig'.default.ChangeSizeMaxNA;
        MinAddPts=class'MMRandomConfig'.default.ChangeSizeMinAddPts;
        MaxAddPts=class'MMRandomConfig'.default.ChangeSizeMaxAddPts;
        break;
      case 1 :
        AllowChange=class'MMRandomConfig'.default.ChangeHealthAllow;
        ChangeProbability=class'MMRandomConfig'.default.ChangeHealthProbability;
        MinFct=class'MMRandomConfig'.default.ChangeHealthMinFct;
        MaxFct=class'MMRandomConfig'.default.ChangeHealthMaxFct;
        MinNA=class'MMRandomConfig'.default.ChangeHealthMinNA;
        MaxNA=class'MMRandomConfig'.default.ChangeHealthMaxNA;
        MinAddPts=class'MMRandomConfig'.default.ChangeHealthMinAddPts;
        MaxAddPts=class'MMRandomConfig'.default.ChangeHealthMaxAddPts;
        BalancedScale=class'MMRandomConfig'.default.BalancedHealthScale;
        break;
      case 2 :
        AllowChange=class'MMRandomConfig'.default.ChangeSpeedGroundAllow;
        ChangeProbability=class'MMRandomConfig'.default.ChangeSpeedGroundProbability;
        MinFct=class'MMRandomConfig'.default.ChangeSpeedGroundMinFct;
        MaxFct=class'MMRandomConfig'.default.ChangeSpeedGroundMaxFct;
        MinNA=class'MMRandomConfig'.default.ChangeSpeedGroundMinNA;
        MaxNA=class'MMRandomConfig'.default.ChangeSpeedGroundMaxNA;
        MinAddPts=class'MMRandomConfig'.default.ChangeSpeedGroundMinAddPts;
        MaxAddPts=class'MMRandomConfig'.default.ChangeSpeedGroundMaxAddPts;
        BalancedScale=class'MMRandomConfig'.default.BalancedGroundSpeedScale;
        break;
      case 3 :
        AllowChange=class'MMRandomConfig'.default.ChangeSpeedAirAllow;
        ChangeProbability=class'MMRandomConfig'.default.ChangeSpeedAirProbability;
        MinFct=class'MMRandomConfig'.default.ChangeSpeedAirMinFct;
        MaxFct=class'MMRandomConfig'.default.ChangeSpeedAirMaxFct;
        MinNA=class'MMRandomConfig'.default.ChangeSpeedAirMinNA;
        MaxNA=class'MMRandomConfig'.default.ChangeSpeedAirMaxNA;
        MinAddPts=class'MMRandomConfig'.default.ChangeSpeedAirMinAddPts;
        MaxAddPts=class'MMRandomConfig'.default.ChangeSpeedAirMaxAddPts;
        BalancedScale=class'MMRandomConfig'.default.BalancedAirSpeedScale;
        break;
      case 4 :
        AllowChange=class'MMRandomConfig'.default.ChangeSpeedWaterAllow;
        ChangeProbability=class'MMRandomConfig'.default.ChangeSpeedWaterProbability;
        MinFct=class'MMRandomConfig'.default.ChangeSpeedWaterMinFct;
        MaxFct=class'MMRandomConfig'.default.ChangeSpeedWaterMaxFct;
        MinNA=class'MMRandomConfig'.default.ChangeSpeedWaterMinNA;
        MaxNA=class'MMRandomConfig'.default.ChangeSpeedWaterMaxNA;
        MinAddPts=class'MMRandomConfig'.default.ChangeSpeedWaterMinAddPts;
        MaxAddPts=class'MMRandomConfig'.default.ChangeSpeedWaterMaxAddPts;
        BalancedScale=class'MMRandomConfig'.default.BalancedWaterSpeedScale;
        break;
      case 5 :
        AllowChange=class'MMRandomConfig'.default.ChangeDamageAllow;
        ChangeProbability=class'MMRandomConfig'.default.ChangeDamageProbability;
        MinFct=class'MMRandomConfig'.default.ChangeDamageMinFct;
        MaxFct=class'MMRandomConfig'.default.ChangeDamageMaxFct;
        MinNA=0;
        MaxNA=0;
        MinAddPts=class'MMRandomConfig'.default.ChangeDamageMinAddPts;
        MaxAddPts=class'MMRandomConfig'.default.ChangeDamageMaxAddPts;
        BalancedScale=class'MMRandomConfig'.default.BalancedDamageScale;
        break;
    }

  AllowChangeCheckBox.Checked(AllowChange);
  ProbabilityEdit.SetValue(ChangeProbability);
  MinFctEdit.SetValue(MinFct);
  MaxFctEdit.SetValue(MaxFct);
  MinNAEdit.SetValue(MinNA);
  MaxNAEdit.SetValue(MaxNA);
  MinAddPtsEdit.SetValue(MinAddPts);
  MaxAddPtsEdit.SetValue(MaxAddPts);
  BalancedScaleEdit.SetValue(BalancedScale);

  previous_attribute=ChangeWhatCombo.GetIndex();
}

function BalancedOnChange(GUIComponent Sender)
{
  AllowChangeOnChange(Sender);
}

function AllowChangeOnChange(GUIComponent Sender)
{
  if( AllowChangeCheckBox.IsChecked() && BalancedCheckBox.IsChecked() && ChangeWhatCombo.GetIndex()>0 )
    BalancedScaleEdit.EnableMe();
  else
    BalancedScaleEdit.DisableMe();
  if(AllowChangeCheckBox.IsChecked() && !(BalancedCheckBox.IsChecked() && ChangeWhatCombo.GetIndex() > 0) )
    {
      ProbabilityEdit.EnableMe();
      MinFctEdit.EnableMe();
      MaxFctEdit.EnableMe();
      MinAddPtsEdit.EnableMe();
      MaxAddPtsEdit.EnableMe();
      if( ChangeWhatCombo.GetIndex() < 5 )
        {
          MinNAEdit.EnableMe();
          MaxNAEdit.EnableMe();
        }
      else
        {
          MinNAEdit.DisableMe();
          MaxNAEdit.DisableMe();
        }
    }
 else
    {
      ProbabilityEdit.DisableMe();
      MinFctEdit.DisableMe();
      MaxFctEdit.DisableMe();
      MinNAEdit.DisableMe();
      MaxNAEdit.DisableMe();
      MinAddPtsEdit.DisableMe();
      MaxAddPtsEdit.DisableMe();
    }
}

function AvailableScoringOptions()
{
  if( ScoreRandomizedCheckBox.IsChecked() )
    {
      ScoreProbabilityEdit.EnableMe();
      ScoreMinFctEdit.EnableMe();
      ScoreMaxFctEdit.EnableMe();
    }
  else
    {
      ScoreProbabilityEdit.DisableMe();
      ScoreMinFctEdit.DisableMe();
      ScoreMaxFctEdit.DisableMe();
    }
}

function ScoreCalculatedOnChange(GUIComponent Sender)
{
  if( moCheckBox(Sender).Caption == "Score Calculated" )
    {
      if( ScoreCalculatedCheckBox.IsChecked() )
       ScoreRandomizedCheckBox.Checked(False);
    }
  else
    {
      if( ScoreRandomizedCheckBox.IsChecked() )
        ScoreCalculatedCheckBox.Checked(False);
    }
  AvailableScoringOptions();
}

defaultproperties
{
	Begin Object Class=moComboBox Name=cbChangeWhat
		ComponentJustification=TXTA_Left
		CaptionWidth=0.470000
		Caption="Attribute"
		OnCreateComponent=cbChangeWhat.InternalOnCreateComponent
		IniOption="@INTERNAL"
		WinTop=0.210000
		WinLeft=0.020000
		WinWidth=0.470000
		WinHeight=0.040000
		TabOrder=0
		OnChange=Tab_RandomConfigPage.ChangeWhatChanged
	End Object
	ChangeWhatCombo=moComboBox'NPAMonsterManager.Tab_RandomConfigPage.cbChangeWhat'

	Begin Object Class=moFloatEdit Name=feProbability
		MinValue=0.010000
		MaxValue=1.000000
		Step=0.050000
		CaptionWidth=0.720000
		Caption="Change Probability"
		OnCreateComponent=feProbability.InternalOnCreateComponent
		Hint="Probability of change happening (0.1=rare to 1.0=always)"
		WinTop=0.390000
		WinLeft=0.020000
		WinWidth=0.470000
		TabOrder=3
	End Object
	ProbabilityEdit=moFloatEdit'NPAMonsterManager.Tab_RandomConfigPage.feProbability'

	Begin Object Class=moFloatEdit Name=feMinFct
		Step=0.250000
		CaptionWidth=0.720000
		Caption="Minimum Random Factor"
		OnCreateComponent=feMinFct.InternalOnCreateComponent
		Hint="Lowest possible factor to be applied"
		WinTop=0.450000
		WinLeft=0.020000
		WinWidth=0.470000
		TabOrder=4
	End Object
	MinFctEdit=moFloatEdit'NPAMonsterManager.Tab_RandomConfigPage.feMinFct'

	Begin Object Class=moFloatEdit Name=feMaxFct
		Step=0.250000
		CaptionWidth=0.720000
		Caption="Maximum Random Factor"
		OnCreateComponent=feMaxFct.InternalOnCreateComponent
		Hint="Highest possible factor to be applied"
		WinTop=0.510000
		WinLeft=0.020000
		WinWidth=0.470000
		TabOrder=5
	End Object
	MaxFctEdit=moFloatEdit'NPAMonsterManager.Tab_RandomConfigPage.feMaxFct'

	Begin Object Class=moFloatEdit Name=feMinAddPts
		Step=1.000000
		CaptionWidth=0.720000
		Caption="Minimum Point Adj."
		OnCreateComponent=feMinAddPts.InternalOnCreateComponent
		Hint="Point adjustment that would be made if the lowest random factor was applied"
		WinTop=0.690000
		WinLeft=0.020000
		WinWidth=0.470000
		TabOrder=8
	End Object
	MinAddPtsEdit=moFloatEdit'NPAMonsterManager.Tab_RandomConfigPage.feMinAddPts'

	Begin Object Class=moFloatEdit Name=feMaxAddPts
		Step=1.000000
		CaptionWidth=0.720000
		Caption="Maximum Point Adj."
		OnCreateComponent=feMaxAddPts.InternalOnCreateComponent
		Hint="Point adjustment that would be made if the highest random factor was applied"
		WinTop=0.750000
		WinLeft=0.020000
		WinWidth=0.470000
		TabOrder=9
	End Object
	MaxAddPtsEdit=moFloatEdit'NPAMonsterManager.Tab_RandomConfigPage.feMaxAddPts'

	Begin Object Class=moFloatEdit Name=feScoreProbability
		MinValue=0.010000
		MaxValue=1.000000
		Step=0.050000
		CaptionWidth=0.690000
		Caption="Probability"
		OnCreateComponent=feScoreProbability.InternalOnCreateComponent
		Hint="The probability that the random scoring ajustment will be applied (0.1=rare to 1.0=always)"
		WinTop=0.390000
		WinLeft=0.560000
		WinWidth=0.420000
		TabOrder=14
	End Object
	ScoreProbabilityEdit=moFloatEdit'NPAMonsterManager.Tab_RandomConfigPage.feScoreProbability'

	Begin Object Class=moFloatEdit Name=feScoreMinFct
		Step=0.050000
		CaptionWidth=0.690000
		Caption="Minimum Factor"
		OnCreateComponent=feScoreMinFct.InternalOnCreateComponent
		Hint="Lowest possible factor to be applied to score"
		WinTop=0.450000
		WinLeft=0.560000
		WinWidth=0.420000
		TabOrder=15
	End Object
	ScoreMinFctEdit=moFloatEdit'NPAMonsterManager.Tab_RandomConfigPage.feScoreMinFct'

	Begin Object Class=moFloatEdit Name=feScoreMaxFct
		Step=0.050000
		CaptionWidth=0.690000
		Caption="Maximum Factor"
		OnCreateComponent=feScoreMaxFct.InternalOnCreateComponent
		Hint="Highest possible factor to be applied to score"
		WinTop=0.510000
		WinLeft=0.560000
		WinWidth=0.420000
		TabOrder=16
	End Object
	ScoreMaxFctEdit=moFloatEdit'NPAMonsterManager.Tab_RandomConfigPage.feScoreMaxFct'

	Begin Object Class=moFloatEdit Name=feBalancedScale
		Step=0.250000
		CaptionWidth=0.720000
		Caption="Balanced Scale"
		OnCreateComponent=feBalancedScale.InternalOnCreateComponent
		Hint="The % change on this attribute based on Size % change"
		WinTop=0.810000
		WinLeft=0.020000
		WinWidth=0.470000
		TabOrder=10
	End Object
	BalancedScaleEdit=moFloatEdit'NPAMonsterManager.Tab_RandomConfigPage.feBalancedScale'

	Begin Object Class=moNumericEdit Name=neMinNA
		MinValue=0
		CaptionWidth=0.720000
		Caption="Minimum to Not Apply"
		OnCreateComponent=neMinNA.InternalOnCreateComponent
		Hint="The lowest value the monster can have where the Minimum Random Factor will have an affect"
		WinTop=0.570000
		WinLeft=0.020000
		WinWidth=0.470000
		TabOrder=6
	End Object
	MinNAEdit=moNumericEdit'NPAMonsterManager.Tab_RandomConfigPage.neMinNA'

	Begin Object Class=moNumericEdit Name=neMaxNA
		MinValue=0
		CaptionWidth=0.720000
		Caption="Maximum to Not Apply"
		OnCreateComponent=neMaxNA.InternalOnCreateComponent
		Hint="The highest value the monster can have where the Maximum Random Factor will have an affect"
		WinTop=0.630000
		WinLeft=0.020000
		WinWidth=0.470000
		TabOrder=7
	End Object
	MaxNAEdit=moNumericEdit'NPAMonsterManager.Tab_RandomConfigPage.neMaxNA'

	Begin Object Class=moCheckBox Name=cbAllowChange
		ComponentJustification=TXTA_Left
		CaptionWidth=0.900000
		Caption="Allow Changes"
		OnCreateComponent=cbAllowChange.InternalOnCreateComponent
		Hint="Allow changes to be made to the selected attribute during game play"
		WinTop=0.330000
		WinLeft=0.020000
		WinWidth=0.490000
		WinHeight=0.040000
		TabOrder=2
		OnChange=Tab_RandomConfigPage.AllowChangeOnChange
	End Object
	AllowChangeCheckBox=moCheckBox'NPAMonsterManager.Tab_RandomConfigPage.cbAllowChange'

	Begin Object Class=moCheckBox Name=cbBalanced
		ComponentJustification=TXTA_Left
		CaptionWidth=0.900000
		Caption="Balanced"
		OnCreateComponent=cbBalanced.InternalOnCreateComponent
		Hint="Health and Speed will be balanced based on Size changes"
		WinTop=0.270000
		WinLeft=0.020000
		WinWidth=0.490000
		WinHeight=0.040000
		TabOrder=1
		OnChange=Tab_RandomConfigPage.BalancedOnChange
	End Object
	BalancedCheckBox=moCheckBox'NPAMonsterManager.Tab_RandomConfigPage.cbBalanced'

	Begin Object Class=moCheckBox Name=cbScoreCalculated
		ComponentJustification=TXTA_Left
		CaptionWidth=0.740000
		Caption="Score Calculated"
		OnCreateComponent=cbScoreCalculated.InternalOnCreateComponent
		Hint="Calculate score changes as configured for each attribute"
		WinTop=0.210000
		WinLeft=0.560000
		WinWidth=0.520000
		WinHeight=0.040000
		TabOrder=11
		OnChange=Tab_RandomConfigPage.ScoreCalculatedOnChange
	End Object
	ScoreCalculatedCheckBox=moCheckBox'NPAMonsterManager.Tab_RandomConfigPage.cbScoreCalculated'

	Begin Object Class=moCheckBox Name=cbScoreRandomized
		ComponentJustification=TXTA_Left
		CaptionWidth=0.740000
		Caption="Score Randomized"
		OnCreateComponent=cbScoreRandomized.InternalOnCreateComponent
		Hint="Randomly make score value changes (overrides Score Calculated)"
		WinTop=0.330000
		WinLeft=0.560000
		WinWidth=0.520000
		WinHeight=0.040000
		TabOrder=13
		OnChange=Tab_RandomConfigPage.ScoreCalculatedOnChange
	End Object
	ScoreRandomizedCheckBox=moCheckBox'NPAMonsterManager.Tab_RandomConfigPage.cbScoreRandomized'

	Begin Object Class=moCheckBox Name=cbScoreAdditive
		ComponentJustification=TXTA_Left
		CaptionWidth=0.740000
		Caption="Score Additive"
		OnCreateComponent=cbScoreAdditive.InternalOnCreateComponent
		Hint="Scoring values will be added to the default values, if unchecked the values will be multiplied (be careful)"
		WinTop=0.270000
		WinLeft=0.560000
		WinWidth=0.520000
		WinHeight=0.040000
		TabOrder=12
	End Object
	ScoreAdditiveCheckBox=moCheckBox'NPAMonsterManager.Tab_RandomConfigPage.cbScoreAdditive'

	Begin Object Class=GUILabel Name=lblDialogText
		Caption="Random Monster Change Configuration"
		TextAlign=TXTA_Center
		TextColor=(B=0,G=220,R=220)
		TextFont="UT2LargeFont"
		WinTop=0.020000
		WinHeight=32.000000
	End Object
	DialogText=GUILabel'NPAMonsterManager.Tab_RandomConfigPage.lblDialogText'

	Begin Object Class=GUILabel Name=lblScoreText
		Caption="Attribute Adjustments                    Scoring Adjustments"
		TextAlign=TXTA_Center
		TextColor=(B=0,G=240,R=240)
		TextFont="MediumFont"
		WinTop=0.130000
		WinHeight=32.000000
	End Object
	ScoreText=GUILabel'NPAMonsterManager.Tab_RandomConfigPage.lblScoreText'

}
