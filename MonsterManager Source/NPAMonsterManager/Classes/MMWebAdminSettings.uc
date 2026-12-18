//=============================================================================
// MMWebAdminSettings: MonsterManager's WebAdmin settings pages (its PlayInfo).
//
// MutMonsterManager.FillPlayInfo hands off here when bUseWebAdmin is set. The
// settings stay on the classes and INI keys they always used: MutMonsterManager,
// MMMonsters, MMRandomConfig, MMWaveConfig, MMExtremeWaveConfig,
// MMMonsterOverride, MMClanConfig and the MMWebServer*Temp classes. WebAdmin
// runs FillPlayInfo for every page it draws, so this is also where the Temp
// classes' pending save and delete requests are applied and written out.
// MM is the mutator class WebAdmin asked (MutMonsterManager or a subclass).
//=============================================================================
class MMWebAdminSettings extends Object
    abstract;

static function FillPlayInfo(PlayInfo PlayInfo, class<MutMonsterManager> MM)
{
  local int i,cnt,wave,moindex,moindex1;
  local string s,MonsterList,CurrMonsterClass,PrevMonsterClass,ApplyList,MonsterName;
  local bool fnd;

  PlayInfo.AddClass(MM);

  PlayInfo.AddSetting("Monster Manager","bUseMonsterConfigs",MM.default.bUseMonsterConfigsDispText,0,0,"Check");
  PlayInfo.AddSetting("Monster Manager","bUseRandomConfigs",MM.default.bUseRandomConfigsDispText,0,0,"Check");
  PlayInfo.AddSetting("Monster Manager","bUseGibReduction",MM.default.bUseGibReductionDispText,0,0,"Check");
  PlayInfo.AddSetting("Monster Manager","bUseKillSound",MM.default.bUseKillSoundDispText,0,0,"Check");

  if( !MM.default.bIsMMInvasion )
    {
      PlayInfo.AddSetting("Monster Manager","bUseWaves",MM.default.bUseWavesDispText,0,0,"Check");
      PlayInfo.AddSetting("Monster Manager","bUseMonsterCountMgmt",MM.default.bUseMonsterCountMgmtDispText,0,0,"Check");
      PlayInfo.AddSetting("Monster Manager","bTeamWin",MM.default.bTeamWinDispText,0,0,"Check");
    }
  else
    PlayInfo.AddSetting("Monster Manager","bUseClan",MM.default.bUseClanDispText,0,1,"Check");

  PlayInfo.AddSetting("Monster Manager","bShowMonsterHealth",MM.default.bShowMonsterHealthDispText,0,1,"Check");

  PlayInfo.PopClass();

  PlayInfo.AddClass(class'MMWebServerMonsterTemp');

//=============================== monsters =====================================

  MonsterList = ";;";
  for(i=0;i<class'MMMonsters'.default.MonsterTable.length;i++)
    MonsterList $= class'MMMonsters'.default.MonsterTable[i].MonsterClassName $ ";" $ class'MMMonsters'.default.MonsterTable[i].MonsterClassName $";";

  if( class'MMWebServerMonsterTemp'.default.SelectMonsterClassName == "" )
    class'MMWebServerMonsterTemp'.default.DeleteSettings = false;

  if( class'MMWebServerMonsterTemp'.default.SaveSettings &&
      class'MMWebServerMonsterTemp'.default.MonsterName != "" &&
      class'MMWebServerMonsterTemp'.default.MonsterClassName != "" )
    {
      class'MMWebServerMonsterTemp'.default.DeleteSettings = false;

      i=0;
      fnd = false;
      while( i<class'MMMonsters'.default.MonsterTable.length && !fnd )
        {
          if( class'MMMonsters'.default.MonsterTable[i].MonsterClassName == class'MMWebServerMonsterTemp'.default.SelectMonsterClassName )
            {
              fnd = true;
              class'MMMonsters'.default.MonsterTable[i].MonsterName = class'MMWebServerMonsterTemp'.default.MonsterName;
              class'MMMonsters'.default.MonsterTable[i].bUseMonster = class'MMWebServerMonsterTemp'.default.bUseMonster;
              class'MMMonsters'.default.MonsterTable[i].bUseGibReduction = class'MMWebServerMonsterTemp'.default.bUseGibReduction;
            }
          else
            i++;
        }
      if( !fnd )
        {
          i = class'MMMonsters'.default.MonsterTable.Length;
          class'MMMonsters'.default.MonsterTable.Insert(i,1);
          class'MMMonsters'.default.MonsterTable[i].MonsterName = class'MMWebServerMonsterTemp'.default.MonsterName;
          class'MMMonsters'.default.MonsterTable[i].MonsterClassName = class'MMWebServerMonsterTemp'.default.MonsterClassName;
          class'MMMonsters'.default.MonsterTable[i].bUseMonster = class'MMWebServerMonsterTemp'.default.bUseMonster;
          class'MMMonsters'.default.MonsterTable[i].bUseGibReduction = class'MMWebServerMonsterTemp'.default.bUseGibReduction;
        }
      class'MMMonsters'.static.StaticSaveConfig();
    }

  if( class'MMWebServerMonsterTemp'.default.DeleteSettings )
    {
      i=0;
      fnd = false;
      while( i<class'MMMonsters'.default.MonsterTable.length && !fnd )
        {
          if( class'MMMonsters'.default.MonsterTable[i].MonsterClassName == class'MMWebServerMonsterTemp'.default.SelectMonsterClassName )
            {
              fnd = true;
              class'MMMonsters'.default.MonsterTable.Remove(i,1);
              class'MMMonsters'.static.StaticSaveConfig();
              class'MMWebServerMonsterTemp'.default.SelectMonsterClassName = "";
            }
          else
            i++;
        }
    }

  class'MMWebServerMonsterTemp'.default.SaveSettings = false;
  class'MMWebServerMonsterTemp'.default.DeleteSettings = false;

  if( class'MMWebServerMonsterTemp'.default.SelectMonsterClassName != "" )
    {
      class'MMWebServerMonsterTemp'.default.MonsterClassName = class'MMWebServerMonsterTemp'.default.SelectMonsterClassName;
      i=0;
      fnd = false;
      while( i<class'MMMonsters'.default.MonsterTable.length && !fnd )
        {
          if( class'MMMonsters'.default.MonsterTable[i].MonsterClassName == class'MMWebServerMonsterTemp'.default.SelectMonsterClassName )
            {
              class'MMWebServerMonsterTemp'.default.MonsterName = class'MMMonsters'.default.MonsterTable[i].MonsterName;
              class'MMWebServerMonsterTemp'.default.bUseMonster = class'MMMonsters'.default.MonsterTable[i].bUseMonster;
              class'MMWebServerMonsterTemp'.default.bUseGibReduction = class'MMMonsters'.default.MonsterTable[i].bUseGibReduction;
              fnd = true;
            }
          else
            i++;
        }
      if( !fnd )
        {
          class'MMWebServerMonsterTemp'.default.MonsterName = "";
          class'MMWebServerMonsterTemp'.default.bUseMonster = false;
          class'MMWebServerMonsterTemp'.default.bUseGibReduction = false;
        }

      class'MMWebServerMonsterTemp'.default.MonsterStats =
        class'MMMonsters'.static.GetMonsterStats(class'MMMonsters'.static.LoadMonsterClass(class'MMWebServerMonsterTemp'.default.SelectMonsterClassName));

      PlayInfo.AddSetting("Monsters","MonsterStats","Monster Stats (read only)",0,1,"Text","120");
      PlayInfo.AddSetting("Monsters","DeleteSettings","Delete This Monster (Press Refresh after Accept)",0,7,"Check");
    }
  else
    class'MMWebServerMonsterTemp'.default.MonsterStats = "";
  class'MMWebServerMonsterTemp'.static.StaticSaveConfig();

  PlayInfo.AddSetting("Monsters","SelectMonsterClassName", "Select Monster class (Press Refresh after Accept)" , 0, 0, "Select",MonsterList);
  PlayInfo.AddSetting("Monsters","MonsterName","Monster Name",0,2,"Text","35");
  PlayInfo.AddSetting("Monsters","MonsterClassName","Monster Class",0,3,"Text","50");
  PlayInfo.AddSetting("Monsters","bUseMonster","Use Monster",0,4,"Check");
  PlayInfo.AddSetting("Monsters","bUseGibReduction","Use GIB Reduction",0,5,"Check");
  PlayInfo.AddSetting("Monsters","SaveSettings","Save These Settings (Press Refresh after Accept)",0,6,"Check");

  PlayInfo.PopClass();

//==============================================================================

  PlayInfo.AddClass(class'MMRandomConfig');

  PlayInfo.AddSetting("Monster Mgr Scoring","ScoreCalculated","Score Calculated",0,0,"Check");
  PlayInfo.AddSetting("Monster Mgr Scoring","ScoreRandomized","Score Randomized",0,1,"Check");
  PlayInfo.AddSetting("Monster Mgr Scoring","ScoreAdditive","Score Additive",0,2,"Check");
  PlayInfo.AddSetting("Monster Mgr Scoring","ScoreChangeProbability","Score Change Probability",0,3,"Text","8;0.0:1.0");
  PlayInfo.AddSetting("Monster Mgr Scoring","ScoreChangeMinFct","Score Minimum Factor",0,4,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Scoring","ScoreChangeMaxFct","Score Maximum Factor",0,5,"Text","8;-9999.0000:9999.0000");

  PlayInfo.AddSetting("Monster Mgr Size","ChangeSizeAllow","Allow Size Change",0,0,"Check");
  PlayInfo.AddSetting("Monster Mgr Size","ChangeSizeProbability","Size Change Probability",0,1,"Text","8;0.0:1.0");
  PlayInfo.AddSetting("Monster Mgr Size","ChangeSizeMinFct","Size Minimum Factor",0,2,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Size","ChangeSizeMaxFct","Size Maximum Factor",0,3,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Size","ChangeSizeMinNA","Size Minimum N/A",0,4,"Text","8;0.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Size","ChangeSizeMaxNA","Size Maximum N/A",0,5,"Text","8;0.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Size","ChangeSizeMinAddPts","Size Min Pts",0,6,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Size","ChangeSizeMaxAddPts","Size Max Pts",0,7,"Text","8;-9999.0000:9999.0000");

  PlayInfo.AddSetting("Monster Mgr Health","ChangeHealthAllow","Allow Health Change",0,0,"Check");
  PlayInfo.AddSetting("Monster Mgr Health","ChangeHealthProbability","Health Change Probability",0,1,"Text","8;0.0:1.0");
  PlayInfo.AddSetting("Monster Mgr Health","ChangeHealthMinFct","Health Minimum Factor",0,2,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Health","ChangeHealthMaxFct","Health Maximum Factor",0,3,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Health","ChangeHealthMinNA","Health Minimum N/A",0,4,"Text","8;0.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Health","ChangeHealthMaxNA","Health Maximum N/A",0,5,"Text","8;0.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Health","ChangeHealthMinAddPts","Health Min Pts",0,6,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Health","ChangeHealthMaxAddPts","Health Max Pts",0,7,"Text","8;-9999.0000:9999.0000");

  PlayInfo.AddSetting("Monster Mgr Ground Spd","ChangeSpeedGroundAllow","Allow Ground Speed Change",0,0,"Check");
  PlayInfo.AddSetting("Monster Mgr Ground Spd","ChangeSpeedGroundProbability","Ground Speed Change Probability",0,1,"Text","8;0.0:1.0");
  PlayInfo.AddSetting("Monster Mgr Ground Spd","ChangeSpeedGroundMinFct","Ground Speed Minimum Factor",0,2,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Ground Spd","ChangeSpeedGroundMaxFct","Ground Speed Maximum Factor",0,3,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Ground Spd","ChangeSpeedGroundMinNA","Ground Speed Minimum N/A",0,4,"Text","8;0.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Ground Spd","ChangeSpeedGroundMaxNA","Ground Speed Maximum N/A",0,5,"Text","8;0.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Ground Spd","ChangeSpeedGroundMinAddPts","Ground Speed Min Pts",0,6,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Ground Spd","ChangeSpeedGroundMaxAddPts","Ground Speed Max Pts",0,7,"Text","8;-9999.0000:9999.0000");

  PlayInfo.AddSetting("Monster Mgr Air Spd","ChangeSpeedAirAllow","Allow Air Speed Change",0,0,"Check");
  PlayInfo.AddSetting("Monster Mgr Air Spd","ChangeSpeedAirProbability","Air Speed Change Probability",0,1,"Text","8;0.0:1.0");
  PlayInfo.AddSetting("Monster Mgr Air Spd","ChangeSpeedAirMinFct","Air Speed Minimum Factor",0,2,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Air Spd","ChangeSpeedAirMaxFct","Air Speed Maximum Factor",0,3,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Air Spd","ChangeSpeedAirMinNA","Air Speed Minimum N/A",0,4,"Text","8;0.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Air Spd","ChangeSpeedAirMaxNA","Air Speed Maximum N/A",0,5,"Text","8;0.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Air Spd","ChangeSpeedAirMinAddPts","Air Speed Min Pts",0,6,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Air Spd","ChangeSpeedAirMaxAddPts","Air Speed Max Pts",0,7,"Text","8;-9999.0000:9999.0000");

  PlayInfo.AddSetting("Monster Mgr Water Spd","ChangeSpeedWaterAllow","Allow Water Speed Change",0,0,"Check");
  PlayInfo.AddSetting("Monster Mgr Water Spd","ChangeSpeedWaterProbability","Water Speed Change Probability",0,1,"Text","8;0.0:1.0");
  PlayInfo.AddSetting("Monster Mgr Water Spd","ChangeSpeedWaterMinFct","Water Speed Minimum Factor",0,2,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Water Spd","ChangeSpeedWaterMaxFct","Water Speed Maximum Factor",0,3,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Water Spd","ChangeSpeedWaterMinNA","Water Speed Minimum N/A",0,4,"Text","8;0.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Water Spd","ChangeSpeedWaterMaxNA","Water Speed Maximum N/A",0,5,"Text","8;0.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Water Spd","ChangeSpeedWaterMinAddPts","Water Speed Min Pts",0,6,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Water Spd","ChangeSpeedWaterMaxAddPts","Water Speed Max Pts",0,7,"Text","8;-9999.0000:9999.0000");

  PlayInfo.AddSetting("Monster Mgr Damage","ChangeDamageAllow","Allow Damage Change",0,0,"Check");
  PlayInfo.AddSetting("Monster Mgr Damage","ChangeDamageProbability","Damage Change Probability",0,1,"Text","8;0.0:1.0");
  PlayInfo.AddSetting("Monster Mgr Damage","ChangeDamageMinFct","Damage Minimum Factor",0,2,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Damage","ChangeDamageMaxFct","Damage Maximum Factor",0,3,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Damage","ChangeDamageMinAddPts","Damage Min Pts",0,6,"Text","8;-9999.0000:9999.0000");
  PlayInfo.AddSetting("Monster Mgr Damage","ChangeDamageMaxAddPts","Damage Max Pts",0,7,"Text","8;-9999.0000:9999.0000");

  PlayInfo.PopClass();

  PlayInfo.AddClass(class'MMWebServerWaveTemp');

  if( !MM.default.bIsMMInvasion )
    {

      wave=class'MMWebServerWaveTemp'.default.WaveNum;
      if( class'MMWebServerWaveTemp'.default.PrevWaveNum != wave )
        {
          class'MMWebServerWaveTemp'.default.Monster00 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[0];
          class'MMWebServerWaveTemp'.default.Weight00 = class'MMWaveConfig'.default.Waves[wave].Weight[0];
          class'MMWebServerWaveTemp'.default.Monster01 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[1];
          class'MMWebServerWaveTemp'.default.Weight01 = class'MMWaveConfig'.default.Waves[wave].Weight[1];
          class'MMWebServerWaveTemp'.default.Monster02 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[2];
          class'MMWebServerWaveTemp'.default.Weight02 = class'MMWaveConfig'.default.Waves[wave].Weight[2];
          class'MMWebServerWaveTemp'.default.Monster03 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[3];
          class'MMWebServerWaveTemp'.default.Weight03 = class'MMWaveConfig'.default.Waves[wave].Weight[3];
          class'MMWebServerWaveTemp'.default.Monster04 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[4];
          class'MMWebServerWaveTemp'.default.Weight04 = class'MMWaveConfig'.default.Waves[wave].Weight[4];
          class'MMWebServerWaveTemp'.default.Monster05 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[5];
          class'MMWebServerWaveTemp'.default.Weight05 = class'MMWaveConfig'.default.Waves[wave].Weight[5];
          class'MMWebServerWaveTemp'.default.Monster06 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[6];
          class'MMWebServerWaveTemp'.default.Weight06 = class'MMWaveConfig'.default.Waves[wave].Weight[6];
          class'MMWebServerWaveTemp'.default.Monster07 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[7];
          class'MMWebServerWaveTemp'.default.Weight07 = class'MMWaveConfig'.default.Waves[wave].Weight[7];
          class'MMWebServerWaveTemp'.default.Monster08 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[8];
          class'MMWebServerWaveTemp'.default.Weight08 = class'MMWaveConfig'.default.Waves[wave].Weight[8];
          class'MMWebServerWaveTemp'.default.Monster09 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[9];
          class'MMWebServerWaveTemp'.default.Weight09 = class'MMWaveConfig'.default.Waves[wave].Weight[9];
          class'MMWebServerWaveTemp'.default.Monster10 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[10];
          class'MMWebServerWaveTemp'.default.Weight10 = class'MMWaveConfig'.default.Waves[wave].Weight[10];
          class'MMWebServerWaveTemp'.default.Monster11 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[11];
          class'MMWebServerWaveTemp'.default.Weight11 = class'MMWaveConfig'.default.Waves[wave].Weight[11];
          class'MMWebServerWaveTemp'.default.Monster12 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[12];
          class'MMWebServerWaveTemp'.default.Weight12 = class'MMWaveConfig'.default.Waves[wave].Weight[12];
          class'MMWebServerWaveTemp'.default.Monster13 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[13];
          class'MMWebServerWaveTemp'.default.Weight13 = class'MMWaveConfig'.default.Waves[wave].Weight[13];
          class'MMWebServerWaveTemp'.default.Monster14 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[14];
          class'MMWebServerWaveTemp'.default.Weight14 = class'MMWaveConfig'.default.Waves[wave].Weight[14];
          class'MMWebServerWaveTemp'.default.Monster15 = class'MMWaveConfig'.default.Waves[wave].MonsterClass[15];
          class'MMWebServerWaveTemp'.default.Weight15 = class'MMWaveConfig'.default.Waves[wave].Weight[15];
          class'MMWebServerWaveTemp'.default.Fallback = class'MMWaveConfig'.default.Waves[wave].Fallback;
          class'MMWebServerWaveTemp'.default.PrevWaveNum = Wave;
        }
      else
        {
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[0]  = class'MMWebServerWaveTemp'.default.Monster00;
          class'MMWaveConfig'.default.Waves[wave].Weight[0] = class'MMWebServerWaveTemp'.default.Weight00;
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[1]  = class'MMWebServerWaveTemp'.default.Monster01;
          class'MMWaveConfig'.default.Waves[wave].Weight[1] = class'MMWebServerWaveTemp'.default.Weight01;
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[2]  = class'MMWebServerWaveTemp'.default.Monster02;
          class'MMWaveConfig'.default.Waves[wave].Weight[2] = class'MMWebServerWaveTemp'.default.Weight02;
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[3]  = class'MMWebServerWaveTemp'.default.Monster03;
          class'MMWaveConfig'.default.Waves[wave].Weight[3] = class'MMWebServerWaveTemp'.default.Weight03;
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[4]  = class'MMWebServerWaveTemp'.default.Monster04;
          class'MMWaveConfig'.default.Waves[wave].Weight[4] = class'MMWebServerWaveTemp'.default.Weight04;
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[5]  = class'MMWebServerWaveTemp'.default.Monster05;
          class'MMWaveConfig'.default.Waves[wave].Weight[5] = class'MMWebServerWaveTemp'.default.Weight05;
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[6]  = class'MMWebServerWaveTemp'.default.Monster06;
          class'MMWaveConfig'.default.Waves[wave].Weight[6] = class'MMWebServerWaveTemp'.default.Weight06;
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[7]  = class'MMWebServerWaveTemp'.default.Monster07;
          class'MMWaveConfig'.default.Waves[wave].Weight[7] = class'MMWebServerWaveTemp'.default.Weight07;
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[8]  = class'MMWebServerWaveTemp'.default.Monster08;
          class'MMWaveConfig'.default.Waves[wave].Weight[8] = class'MMWebServerWaveTemp'.default.Weight08;
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[9]  = class'MMWebServerWaveTemp'.default.Monster09;
          class'MMWaveConfig'.default.Waves[wave].Weight[9] = class'MMWebServerWaveTemp'.default.Weight09;
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[10] = class'MMWebServerWaveTemp'.default.Monster10;
          class'MMWaveConfig'.default.Waves[wave].Weight[10] = class'MMWebServerWaveTemp'.default.Weight10;
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[11] = class'MMWebServerWaveTemp'.default.Monster11;
          class'MMWaveConfig'.default.Waves[wave].Weight[11] = class'MMWebServerWaveTemp'.default.Weight11;
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[12] = class'MMWebServerWaveTemp'.default.Monster12;
          class'MMWaveConfig'.default.Waves[wave].Weight[12] = class'MMWebServerWaveTemp'.default.Weight12;
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[13] = class'MMWebServerWaveTemp'.default.Monster13;
          class'MMWaveConfig'.default.Waves[wave].Weight[13] = class'MMWebServerWaveTemp'.default.Weight13;
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[14] = class'MMWebServerWaveTemp'.default.Monster14;
          class'MMWaveConfig'.default.Waves[wave].Weight[14] = class'MMWebServerWaveTemp'.default.Weight14;
          class'MMWaveConfig'.default.Waves[wave].MonsterClass[15] = class'MMWebServerWaveTemp'.default.Monster15;
          class'MMWaveConfig'.default.Waves[wave].Weight[15] = class'MMWebServerWaveTemp'.default.Weight15;
          class'MMWaveConfig'.default.Waves[wave].Fallback = class'MMWebServerWaveTemp'.default.Fallback;
          class'MMWaveConfig'.static.StaticSaveConfig();
        }

      MonsterList = ";;";

      for(i=0;i<class'MMMonsters'.default.MonsterTable.length;i++)
        if( class'MMMonsters'.default.MonsterTable[i].bUseMonster )
          MonsterList $= class'MMMonsters'.default.MonsterTable[i].MonsterClassName $ ";" $ class'MMMonsters'.default.MonsterTable[i].MonsterClassName $";";

      PlayInfo.AddSetting("Monster Mgr Wave Select","WaveNum","Wave (press REFRESH after Accept!)",0,0,"Text","2;0:15");

      for(i=0;i<16;i++)
        {
          s=String(i);
          if( Len(s)<2 )
            s = "0" $ s;
          PlayInfo.AddSetting("Monster Mgr Wave " $ wave,"Monster" $ s, "Monster " $ i+1, 0, i*2+1, "Select",MonsterList);
          PlayInfo.AddSetting("Monster Mgr Wave " $ wave,"Weight" $ s, "Weight " $ i+1, 0, i*2+2, "Text","3;1:99");
    	}
      PlayInfo.AddSetting("Monster Mgr Wave " $ wave,"Fallback", "Fallback Monster", 0, 0, "Select",MonsterList);
    }
  else
    {
      wave=class'MMWebServerWaveTemp'.default.WaveNum;
      if( class'MMWebServerWaveTemp'.default.PrevWaveNum != Wave )
        {
          class'MMWebServerWaveTemp'.default.InitialWave = class'MMExtremeWaveConfig'.default.InitialWave;
          class'MMWebServerWaveTemp'.default.FinalWave = class'MMExtremeWaveConfig'.default.FinalWave;
          i = 0;
          cnt = -1;
          while( i < class'MMExtremeWaveConfig'.default.ExtremeWaveInfo.Length && cnt == -1 )
            {
              if( class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[i].WaveNum == wave )
                {
                  class'MMWebServerWaveTemp'.default.WaveMaxMonsters = class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[i].WaveMaxMonsters;
                  class'MMWebServerWaveTemp'.default.WaveMonsterInitCount = class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[i].WaveMonsterInitCount;
                  class'MMWebServerWaveTemp'.default.WaveMonstersPerPlayer = class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[i].WaveMonstersPerPlayer;
                  class'MMWebServerWaveTemp'.default.WaveDuration = class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[i].WaveDuration;
                  class'MMWebServerWaveTemp'.default.WaveDifficulty = class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[i].WaveDifficulty;
                  class'MMWebServerWaveTemp'.default.WaveName = class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[i].WaveName;
                  cnt = i;
                }
               i++;
             }
          if( cnt == -1 )
            {
              class'MMWebServerWaveTemp'.default.WaveMaxMonsters = 40;
              class'MMWebServerWaveTemp'.default.WaveMonsterInitCount = 15;
              class'MMWebServerWaveTemp'.default.WaveMonstersPerPlayer = 5;
              class'MMWebServerWaveTemp'.default.WaveDuration = 60;
              class'MMWebServerWaveTemp'.default.WaveDifficulty = 1.0;
              class'MMWebServerWaveTemp'.default.WaveName = "";
            }
          cnt = 0;
          for(i=0;i<class'MMExtremeWaveConfig'.default.ExtremeWaveMonster.Length;i++)
            if( class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].WaveNum == wave )
              {
                if( class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight == -1)
                  class'MMWebServerWaveTemp'.default.Fallback = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                else
                  {
                    switch( cnt )
                    {
                      case 00 :
                        class'MMWebServerWaveTemp'.default.Monster00 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight00 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 01 :
                        class'MMWebServerWaveTemp'.default.Monster01 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight01 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 02 :
                        class'MMWebServerWaveTemp'.default.Monster02 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight02 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 03 :
                        class'MMWebServerWaveTemp'.default.Monster03 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight03 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 04 :
                        class'MMWebServerWaveTemp'.default.Monster04 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight04 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 05 :
                        class'MMWebServerWaveTemp'.default.Monster05 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight05 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 06 :
                        class'MMWebServerWaveTemp'.default.Monster06 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight06 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 07 :
                        class'MMWebServerWaveTemp'.default.Monster07 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight07 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 08 :
                        class'MMWebServerWaveTemp'.default.Monster08 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight08 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 09 :
                        class'MMWebServerWaveTemp'.default.Monster09 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight09 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 10 :
                        class'MMWebServerWaveTemp'.default.Monster10 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight10 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 11 :
                        class'MMWebServerWaveTemp'.default.Monster11 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight11 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 12 :
                        class'MMWebServerWaveTemp'.default.Monster12 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight12 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 13 :
                        class'MMWebServerWaveTemp'.default.Monster13 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight13 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 14 :
                        class'MMWebServerWaveTemp'.default.Monster14 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight14 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 15 :
                        class'MMWebServerWaveTemp'.default.Monster15 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight15 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 16 :
                        class'MMWebServerWaveTemp'.default.Monster16 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight16 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 17 :
                        class'MMWebServerWaveTemp'.default.Monster17 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight17 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 18 :
                        class'MMWebServerWaveTemp'.default.Monster18 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight18 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 19 :
                        class'MMWebServerWaveTemp'.default.Monster19 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight19 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 20 :
                        class'MMWebServerWaveTemp'.default.Monster20 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight20 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 21 :
                        class'MMWebServerWaveTemp'.default.Monster21 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight21 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 22 :
                        class'MMWebServerWaveTemp'.default.Monster22 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight22 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 23 :
                        class'MMWebServerWaveTemp'.default.Monster23 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight23 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 24 :
                        class'MMWebServerWaveTemp'.default.Monster24 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight24 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 25 :
                        class'MMWebServerWaveTemp'.default.Monster25 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight25 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 26 :
                        class'MMWebServerWaveTemp'.default.Monster26 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight26 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 27 :
                        class'MMWebServerWaveTemp'.default.Monster27 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight27 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 28 :
                        class'MMWebServerWaveTemp'.default.Monster28 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight28 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 29 :
                        class'MMWebServerWaveTemp'.default.Monster29 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight29 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 30 :
                        class'MMWebServerWaveTemp'.default.Monster30 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight30 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 31 :
                        class'MMWebServerWaveTemp'.default.Monster31 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight31 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 32 :
                        class'MMWebServerWaveTemp'.default.Monster32 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight32 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 33 :
                        class'MMWebServerWaveTemp'.default.Monster33 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight33 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 34 :
                        class'MMWebServerWaveTemp'.default.Monster34 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight34 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 35 :
                        class'MMWebServerWaveTemp'.default.Monster35 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight35 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 36 :
                        class'MMWebServerWaveTemp'.default.Monster36 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight36 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 37 :
                        class'MMWebServerWaveTemp'.default.Monster37 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight37 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 38 :
                        class'MMWebServerWaveTemp'.default.Monster38 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight38 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 39 :
                        class'MMWebServerWaveTemp'.default.Monster39 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight39 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 40 :
                        class'MMWebServerWaveTemp'.default.Monster40 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight40 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 41 :
                        class'MMWebServerWaveTemp'.default.Monster41 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight41 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 42 :
                        class'MMWebServerWaveTemp'.default.Monster42 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight42 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 43 :
                        class'MMWebServerWaveTemp'.default.Monster43 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight43 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 44 :
                        class'MMWebServerWaveTemp'.default.Monster44 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight44 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 45 :
                        class'MMWebServerWaveTemp'.default.Monster45 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight45 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 46 :
                        class'MMWebServerWaveTemp'.default.Monster46 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight46 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 47 :
                        class'MMWebServerWaveTemp'.default.Monster47 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight47 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 48 :
                        class'MMWebServerWaveTemp'.default.Monster48 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight48 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                      case 49 :
                        class'MMWebServerWaveTemp'.default.Monster49 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].MonsterClass;
                        class'MMWebServerWaveTemp'.default.Weight49 = class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].Weight;
                    }
                    cnt++;
                  }
              }

          while( cnt < 50 )
            {
              switch( cnt )
                {
                  case 00 :
                    class'MMWebServerWaveTemp'.default.Monster00 = "";
                    class'MMWebServerWaveTemp'.default.Weight00 = 1;
                  case 01 :
                    class'MMWebServerWaveTemp'.default.Monster01 = "";
                    class'MMWebServerWaveTemp'.default.Weight01 = 1;
                  case 02 :
                    class'MMWebServerWaveTemp'.default.Monster02 = "";
                    class'MMWebServerWaveTemp'.default.Weight02 = 1;
                  case 03 :
                    class'MMWebServerWaveTemp'.default.Monster03 = "";
                    class'MMWebServerWaveTemp'.default.Weight03 = 1;
                  case 04 :
                    class'MMWebServerWaveTemp'.default.Monster04 = "";
                    class'MMWebServerWaveTemp'.default.Weight04 = 1;
                  case 05 :
                    class'MMWebServerWaveTemp'.default.Monster05 = "";
                    class'MMWebServerWaveTemp'.default.Weight05 = 1;
                  case 06 :
                    class'MMWebServerWaveTemp'.default.Monster06 = "";
                    class'MMWebServerWaveTemp'.default.Weight06 = 1;
                  case 07 :
                    class'MMWebServerWaveTemp'.default.Monster07 = "";
                    class'MMWebServerWaveTemp'.default.Weight07 = 1;
                  case 08 :
                    class'MMWebServerWaveTemp'.default.Monster08 = "";
                    class'MMWebServerWaveTemp'.default.Weight08 = 1;
                  case 09 :
                    class'MMWebServerWaveTemp'.default.Monster09 = "";
                    class'MMWebServerWaveTemp'.default.Weight09 = 1;
                  case 10 :
                    class'MMWebServerWaveTemp'.default.Monster10 = "";
                    class'MMWebServerWaveTemp'.default.Weight10 = 1;
                  case 11 :
                    class'MMWebServerWaveTemp'.default.Monster11 = "";
                    class'MMWebServerWaveTemp'.default.Weight11 = 1;
                  case 12 :
                    class'MMWebServerWaveTemp'.default.Monster12 = "";
                    class'MMWebServerWaveTemp'.default.Weight12 = 1;
                  case 13 :
                    class'MMWebServerWaveTemp'.default.Monster13 = "";
                    class'MMWebServerWaveTemp'.default.Weight13 = 1;
                  case 14 :
                    class'MMWebServerWaveTemp'.default.Monster14 = "";
                    class'MMWebServerWaveTemp'.default.Weight14 = 1;
                  case 15 :
                    class'MMWebServerWaveTemp'.default.Monster15 = "";
                    class'MMWebServerWaveTemp'.default.Weight15 = 1;
                  case 16 :
                    class'MMWebServerWaveTemp'.default.Monster16 = "";
                    class'MMWebServerWaveTemp'.default.Weight16 = 1;
                  case 17 :
                    class'MMWebServerWaveTemp'.default.Monster17 = "";
                    class'MMWebServerWaveTemp'.default.Weight17 = 1;
                  case 18 :
                    class'MMWebServerWaveTemp'.default.Monster18 = "";
                    class'MMWebServerWaveTemp'.default.Weight18 = 1;
                  case 19 :
                    class'MMWebServerWaveTemp'.default.Monster19 = "";
                    class'MMWebServerWaveTemp'.default.Weight19 = 1;
                  case 20 :
                    class'MMWebServerWaveTemp'.default.Monster20 = "";
                    class'MMWebServerWaveTemp'.default.Weight20 = 1;
                  case 21 :
                    class'MMWebServerWaveTemp'.default.Monster21 = "";
                    class'MMWebServerWaveTemp'.default.Weight21 = 1;
                  case 22 :
                    class'MMWebServerWaveTemp'.default.Monster22 = "";
                    class'MMWebServerWaveTemp'.default.Weight22 = 1;
                  case 23 :
                    class'MMWebServerWaveTemp'.default.Monster23 = "";
                    class'MMWebServerWaveTemp'.default.Weight23 = 1;
                  case 24 :
                    class'MMWebServerWaveTemp'.default.Monster24 = "";
                    class'MMWebServerWaveTemp'.default.Weight24 = 1;
                  case 25 :
                    class'MMWebServerWaveTemp'.default.Monster25 = "";
                    class'MMWebServerWaveTemp'.default.Weight25 = 1;
                  case 26 :
                    class'MMWebServerWaveTemp'.default.Monster26 = "";
                    class'MMWebServerWaveTemp'.default.Weight26 = 1;
                  case 27 :
                    class'MMWebServerWaveTemp'.default.Monster27 = "";
                    class'MMWebServerWaveTemp'.default.Weight27 = 1;
                  case 28 :
                    class'MMWebServerWaveTemp'.default.Monster28 = "";
                    class'MMWebServerWaveTemp'.default.Weight28 = 1;
                  case 29 :
                    class'MMWebServerWaveTemp'.default.Monster29 = "";
                    class'MMWebServerWaveTemp'.default.Weight29 = 1;
                  case 30 :
                    class'MMWebServerWaveTemp'.default.Monster30 = "";
                    class'MMWebServerWaveTemp'.default.Weight30 = 1;
                  case 31 :
                    class'MMWebServerWaveTemp'.default.Monster31 = "";
                    class'MMWebServerWaveTemp'.default.Weight31 = 1;
                  case 32 :
                    class'MMWebServerWaveTemp'.default.Monster32 = "";
                    class'MMWebServerWaveTemp'.default.Weight32 = 1;
                  case 33 :
                    class'MMWebServerWaveTemp'.default.Monster33 = "";
                    class'MMWebServerWaveTemp'.default.Weight33 = 1;
                  case 34 :
                    class'MMWebServerWaveTemp'.default.Monster34 = "";
                    class'MMWebServerWaveTemp'.default.Weight34 = 1;
                  case 35 :
                    class'MMWebServerWaveTemp'.default.Monster35 = "";
                    class'MMWebServerWaveTemp'.default.Weight35 = 1;
                  case 36 :
                    class'MMWebServerWaveTemp'.default.Monster36 = "";
                    class'MMWebServerWaveTemp'.default.Weight36 = 1;
                  case 37 :
                    class'MMWebServerWaveTemp'.default.Monster37 = "";
                    class'MMWebServerWaveTemp'.default.Weight37 = 1;
                  case 38 :
                    class'MMWebServerWaveTemp'.default.Monster38 = "";
                    class'MMWebServerWaveTemp'.default.Weight38 = 1;
                  case 39 :
                    class'MMWebServerWaveTemp'.default.Monster39 = "";
                    class'MMWebServerWaveTemp'.default.Weight39 = 1;
                  case 40 :
                    class'MMWebServerWaveTemp'.default.Monster40 = "";
                    class'MMWebServerWaveTemp'.default.Weight40 = 1;
                  case 41 :
                    class'MMWebServerWaveTemp'.default.Monster41 = "";
                    class'MMWebServerWaveTemp'.default.Weight41 = 1;
                  case 42 :
                    class'MMWebServerWaveTemp'.default.Monster42 = "";
                    class'MMWebServerWaveTemp'.default.Weight42 = 1;
                  case 43 :
                    class'MMWebServerWaveTemp'.default.Monster43 = "";
                    class'MMWebServerWaveTemp'.default.Weight43 = 1;
                  case 44 :
                    class'MMWebServerWaveTemp'.default.Monster44 = "";
                    class'MMWebServerWaveTemp'.default.Weight44 = 1;
                  case 45 :
                    class'MMWebServerWaveTemp'.default.Monster45 = "";
                    class'MMWebServerWaveTemp'.default.Weight45 = 1;
                  case 46 :
                    class'MMWebServerWaveTemp'.default.Monster46 = "";
                    class'MMWebServerWaveTemp'.default.Weight46 = 1;
                  case 47 :
                    class'MMWebServerWaveTemp'.default.Monster47 = "";
                    class'MMWebServerWaveTemp'.default.Weight47 = 1;
                  case 48 :
                    class'MMWebServerWaveTemp'.default.Monster48 = "";
                    class'MMWebServerWaveTemp'.default.Weight48 = 1;
                  case 49 :
                    class'MMWebServerWaveTemp'.default.Monster49 = "";
                    class'MMWebServerWaveTemp'.default.Weight49 = 1;
                }
              cnt++;
            }
          class'MMWebServerWaveTemp'.default.PrevWaveNum = Wave;
        }
      else
        {
          class'MMExtremeWaveConfig'.default.InitialWave = class'MMWebServerWaveTemp'.default.InitialWave;
          class'MMExtremeWaveConfig'.default.FinalWave = class'MMWebServerWaveTemp'.default.FinalWave;
          //remove old wave monsters
          i=0;
          while( i < class'MMExtremeWaveConfig'.default.ExtremeWaveMonster.Length )
            if( class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[i].WaveNum == wave )
              class'MMExtremeWaveConfig'.default.ExtremeWaveMonster.Remove(i,1);
            else
              i++;
          //remove old wave infos
          i=0;
          while( i < class'MMExtremeWaveConfig'.default.ExtremeWaveInfo.Length )
            if( class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[i].WaveNum == wave )
              class'MMExtremeWaveConfig'.default.ExtremeWaveInfo.Remove(i,1);
            else
              i++;

          class'MMExtremeWaveConfig'.default.ExtremeWaveInfo.Insert(0,1);
          class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[0].WaveNum = wave;
          class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[0].WaveMaxMonsters = class'MMWebServerWaveTemp'.default.WaveMaxMonsters;
          class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[0].WaveMonsterInitCount = class'MMWebServerWaveTemp'.default.WaveMonsterInitCount;
          class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[0].WaveMonstersPerPlayer = class'MMWebServerWaveTemp'.default.WaveMonstersPerPlayer;
          class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[0].WaveDuration = class'MMWebServerWaveTemp'.default.WaveDuration;
          class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[0].WaveDifficulty = class'MMWebServerWaveTemp'.default.WaveDifficulty;
          class'MMExtremeWaveConfig'.default.ExtremeWaveInfo[0].WaveName = class'MMWebServerWaveTemp'.default.WaveName;

          class'MMExtremeWaveConfig'.default.ExtremeWaveMonster.Insert(0,1);
          class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[0].WaveNum = wave;
          class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[0].MonsterClass = class'MMWebServerWaveTemp'.default.Fallback;
          class'MMExtremeWaveConfig'.default.ExtremeWaveMonster[0].Weight = -1;

          If (Class'mmwebserverwavetemp'.Default.Monster00 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster00;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight00;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster01 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster01;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight01;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster02 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster02;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight02;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster03 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster03;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight03;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster04 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster04;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight04;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster05 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster05;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight05;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster06 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster06;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight06;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster07 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster07;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight07;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster08 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster08;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight08;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster09 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster09;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight09;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster10 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster10;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight10;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster11 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster11;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight11;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster12 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster12;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight12;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster13 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster13;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight13;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster14 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster14;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight14;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster15 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster15;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight15;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster16 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster16;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight16;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster17 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster17;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight17;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster18 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster18;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight18;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster19 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster19;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight19;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster20 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster20;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight20;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster21 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster21;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight21;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster22 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster22;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight22;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster23 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster23;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight23;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster24 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster24;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight24;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster25 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster25;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight25;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster26 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster26;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight26;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster27 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster27;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight27;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster28 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster28;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight28;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster29 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster29;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight29;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster30 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster30;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight30;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster31 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster31;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight31;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster32 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster32;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight32;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster33 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster33;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight33;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster34 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster34;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight34;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster35 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster35;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight35;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster36 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster36;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight36;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster37 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster37;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight37;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster38 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster38;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight38;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster39 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster39;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight39;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster40 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster40;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight40;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster41 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster41;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight41;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster42 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster42;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight42;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster43 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster43;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight43;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster44 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster44;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight44;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster45 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster45;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight45;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster46 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster46;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight46;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster47 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster47;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight47;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster48 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster48;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight48;
            }
          If (Class'mmwebserverwavetemp'.Default.Monster49 != "")
            {
              Class'mmextremewaveconfig'.Default.Extremewavemonster.Insert(0,1);
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Wavenum = Wave;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Monsterclass = Class'mmwebserverwavetemp'.Default.Monster49;
              Class'mmextremewaveconfig'.Default.Extremewavemonster[0].Weight = Class'mmwebserverwavetemp'.Default.Weight49;
            }

          class'MMExtremeWaveConfig'.static.StaticSaveConfig();
        }

      MonsterList = ";;";
      for(i=0;i<class'MMMonsters'.default.MonsterTable.length;i++)
        if( class'MMMonsters'.default.MonsterTable[i].bUseMonster )
          MonsterList $= class'MMMonsters'.default.MonsterTable[i].MonsterClassName $ ";" $ class'MMMonsters'.default.MonsterTable[i].MonsterClassName $";";

      PlayInfo.AddSetting("Monster Mgr Wave Select","WaveNum","Wave (press REFRESH after Accept!)",0,0,"Text","3;0:999");

      PlayInfo.AddSetting("Monster Mgr Waves","InitialWave","First Wave",0,0,"Text","3;0:999");
      PlayInfo.AddSetting("Monster Mgr Waves","FinalWave","Last Wave",0,1,"Text","3;0:999");

      PlayInfo.AddSetting("Monster Mgr Wave " $ wave,"WaveName", "Wave Name", 0, 0, "Text","25",,True,True);
      PlayInfo.AddSetting("Monster Mgr Wave " $ wave,"WaveMonsterInitCount", "Init Monster Count", 0, 1, "Text","3;1:99");
      PlayInfo.AddSetting("Monster Mgr Wave " $ wave,"WaveMonstersPerPlayer", "Addl Monsters Per Player", 0, 2, "Text","3;1:99");
      PlayInfo.AddSetting("Monster Mgr Wave " $ wave,"WaveMaxMonsters", "Wave Max Monster", 0, 3, "Text","3;1:99");
      PlayInfo.AddSetting("Monster Mgr Wave " $ wave,"WaveDuration", "Wave Duration", 0, 4, "Text","3;1:255");
      PlayInfo.AddSetting("Monster Mgr Wave " $ wave,"WaveDifficulty", "Wave Difficulty", 0, 5, "Text","8;0.0:7.0");
      PlayInfo.AddSetting("Monster Mgr Wave " $ wave,"Fallback", "Fallback Monster", 0, 6, "Select",MonsterList);
      for(i=0;i<50;i++)
        {
          s=String(i);
          if( Len(s)<2 )
            s = "0" $ s;
          PlayInfo.AddSetting("Monster Mgr Wave " $ wave,"Monster" $ s, "Monster " $ i+1, 0, i*2+7, "Select",MonsterList);
          PlayInfo.AddSetting("Monster Mgr Wave " $ wave,"Weight" $ s, "Weight " $ i+1, 0, i*2+8, "Text","3;1:99");
    	}
    }

  PlayInfo.PopClass();

  CurrMonsterClass=class'MMWebServerMonsterOverrideTemp'.default.MonsterClass;
  PrevMonsterClass=class'MMWebServerMonsterOverrideTemp'.default.PrevMonsterClass;
  MonsterName="";

  if( PrevMonsterClass ~= "" )
    {
      class'MMWebServerMonsterOverrideTemp'.default.SaveSettings=False;
      class'MMWebServerMonsterOverrideTemp'.default.DeleteSettings=False;
      class'MMWebServerMonsterOverrideTemp'.static.StaticSaveConfig();
    }
  else
    for(i=0;i<class'MMMonsters'.default.MonsterTable.length;i++)
      if( CurrMonsterClass ~= class'MMMonsters'.default.MonsterTable[i].MonsterClassName )
        MonsterName = class'MMMonsters'.default.MonsterTable[i].MonsterName;

  moindex=-1;
  if( CurrMonsterClass != "" )
    for(i=0;i<class'MMMonsterOverride'.default.MonsterOverrides.Length;i++)
      if( class'MMMonsterOverride'.default.MonsterOverrides[i].MonsterClass ~= CurrMonsterClass )
        moindex = i;
  moindex1 = moindex;

  if( PrevMonsterClass != CurrMonsterClass )
    {
      if( moindex > -1 )
     {
          class'MMWebServerMonsterOverrideTemp'.default.MonsterName = class'MMMonsterOverride'.default.MonsterOverrides[moindex].MonsterName;
          class'MMWebServerMonsterOverrideTemp'.default.Size = class'MMMonsterOverride'.default.MonsterOverrides[moindex].Size;
          class'MMWebServerMonsterOverrideTemp'.default.SizeApply = class'MMMonsterOverride'.default.MonsterOverrides[moindex].SizeApply;
          class'MMWebServerMonsterOverrideTemp'.default.SizeRand = class'MMMonsterOverride'.default.MonsterOverrides[moindex].SizeRand;
          class'MMWebServerMonsterOverrideTemp'.default.Health = class'MMMonsterOverride'.default.MonsterOverrides[moindex].Health;
          class'MMWebServerMonsterOverrideTemp'.default.HealthApply = class'MMMonsterOverride'.default.MonsterOverrides[moindex].HealthApply;
          class'MMWebServerMonsterOverrideTemp'.default.HealthRand = class'MMMonsterOverride'.default.MonsterOverrides[moindex].HealthRand;
          class'MMWebServerMonsterOverrideTemp'.default.SpeedGround = class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedGround;
          class'MMWebServerMonsterOverrideTemp'.default.SpeedGroundApply = class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedGroundApply;
          class'MMWebServerMonsterOverrideTemp'.default.SpeedGroundRand = class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedGroundRand;
          class'MMWebServerMonsterOverrideTemp'.default.SpeedAir = class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedAir;
          class'MMWebServerMonsterOverrideTemp'.default.SpeedAirApply = class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedAirApply;
          class'MMWebServerMonsterOverrideTemp'.default.SpeedAirRand = class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedAirRand;
          class'MMWebServerMonsterOverrideTemp'.default.SpeedWater = class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedWater;
          class'MMWebServerMonsterOverrideTemp'.default.SpeedWaterApply = class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedWaterApply;
          class'MMWebServerMonsterOverrideTemp'.default.SpeedWaterRand = class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedWaterRand;
          class'MMWebServerMonsterOverrideTemp'.default.Score = class'MMMonsterOverride'.default.MonsterOverrides[moindex].Score;
          class'MMWebServerMonsterOverrideTemp'.default.ScoreApply = class'MMMonsterOverride'.default.MonsterOverrides[moindex].ScoreApply;
          class'MMWebServerMonsterOverrideTemp'.default.ScoreRand = class'MMMonsterOverride'.default.MonsterOverrides[moindex].ScoreRand;
          class'MMWebServerMonsterOverrideTemp'.default.MinWave = class'MMMonsterOverride'.default.MonsterOverrides[moindex].MinWave;
          class'MMWebServerMonsterOverrideTemp'.default.MaxWave = class'MMMonsterOverride'.default.MonsterOverrides[moindex].MaxWave;
        }
      else
        {
          class'MMWebServerMonsterOverrideTemp'.static.StaticClearConfig();
          class'MMWebServerMonsterOverrideTemp'.default.MonsterClass = CurrMonsterClass;
        }
      class'MMWebServerMonsterOverrideTemp'.default.PrevMonsterClass = class'MMWebServerMonsterOverrideTemp'.default.MonsterClass;
    }
  else if( class'MMWebServerMonsterOverrideTemp'.default.SaveSettings )
    {
      if( moindex == -1 )
        {
          class'MMMonsterOverride'.default.MonsterOverrides.Insert(class'MMMonsterOverride'.default.MonsterOverrides.Length,1);
          moindex = class'MMMonsterOverride'.default.MonsterOverrides.Length-1;
        }
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].MonsterName = MonsterName;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].MonsterClass = class'MMWebServerMonsterOverrideTemp'.default.MonsterClass;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].Size = class'MMWebServerMonsterOverrideTemp'.default.Size;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].SizeApply = class'MMWebServerMonsterOverrideTemp'.default.SizeApply;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].SizeRand = class'MMWebServerMonsterOverrideTemp'.default.SizeRand;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].Health = class'MMWebServerMonsterOverrideTemp'.default.Health;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].HealthApply = class'MMWebServerMonsterOverrideTemp'.default.HealthApply;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].HealthRand = class'MMWebServerMonsterOverrideTemp'.default.HealthRand;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedGround = class'MMWebServerMonsterOverrideTemp'.default.SpeedGround;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedGroundApply = class'MMWebServerMonsterOverrideTemp'.default.SpeedGroundApply;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedGroundRand = class'MMWebServerMonsterOverrideTemp'.default.SpeedGroundRand;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedAir = class'MMWebServerMonsterOverrideTemp'.default.SpeedAir;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedAirApply = class'MMWebServerMonsterOverrideTemp'.default.SpeedAirApply;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedAirRand = class'MMWebServerMonsterOverrideTemp'.default.SpeedAirRand;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedWater = class'MMWebServerMonsterOverrideTemp'.default.SpeedWater;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedWaterApply = class'MMWebServerMonsterOverrideTemp'.default.SpeedWaterApply;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].SpeedWaterRand = class'MMWebServerMonsterOverrideTemp'.default.SpeedWaterRand;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].Score = class'MMWebServerMonsterOverrideTemp'.default.Score;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].ScoreApply = class'MMWebServerMonsterOverrideTemp'.default.ScoreApply;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].ScoreRand = class'MMWebServerMonsterOverrideTemp'.default.ScoreRand;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].MinWave = class'MMWebServerMonsterOverrideTemp'.default.MinWave;
      class'MMMonsterOverride'.default.MonsterOverrides[moindex].MaxWave = class'MMWebServerMonsterOverrideTemp'.default.MaxWave;
      class'MMMonsterOverride'.static.StaticSaveConfig();
      class'MMWebServerMonsterOverrideTemp'.default.SaveSettings=False;
      class'MMWebServerMonsterOverrideTemp'.default.DeleteSettings=False;
      class'MMWebServerMonsterOverrideTemp'.static.StaticSaveConfig();
    }
  else if( class'MMWebServerMonsterOverrideTemp'.default.DeleteSettings && moindex1 > -1 )
    {
      class'MMMonsterOverride'.default.MonsterOverrides.Remove(moindex1,1);
      class'MMMonsterOverride'.static.StaticSaveConfig();
      class'MMWebServerMonsterOverrideTemp'.static.StaticClearConfig();
      class'MMWebServerMonsterOverrideTemp'.default.MonsterClass = CurrMonsterClass;
      moindex=-1;
    }

  ApplyList = "Add;Add;Multiply;Multiply;Replace;Replace";

  PlayInfo.AddClass(class'MMWebServerMonsterOverrideTemp');
  PlayInfo.AddSetting("Monster Override Select","MonsterClass", "Monster (Press REFRESH after Accept!)", 0, 1, "Select",MonsterList);

  if( class'MMWebServerMonsterOverrideTemp'.default.MonsterClass != "" )
    {
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"Size", "Size", 0, 1, "Text","8;-9999.0000:9999.0000");
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"SizeApply", "Size Application", 0, 2, "Select",ApplyList);
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"SizeRand","Size Random",0,3,"Check");
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"Health", "Health", 0, 4, "Text","8;-9999.0000:9999.0000");
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"HealthApply", "Health Application", 0, 5, "Select",ApplyList);
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"HealthRand","Health Random",0,6,"Check");
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"SpeedGround", "Ground Speed", 0, 7, "Text","8;-9999.0000:9999.0000");
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"SpeedGroundApply", "Ground Speed Application", 0, 8, "Select",ApplyList);
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"SpeedGroundRand","Ground Speed Random",0,9,"Check");
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"SpeedAir", "Air Speed", 0, 10, "Text","8;-9999.0000:9999.0000");
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"SpeedAirApply", "Air Speed Application", 0, 11, "Select",ApplyList);
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"SpeedAirRand","Air Speed Random",0,12,"Check");
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"SpeedWater", "Water Speed", 0, 13, "Text","8;-9999.0000:9999.0000");
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"SpeedWaterApply", "Water Speed Application", 0, 14, "Select",ApplyList);
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"SpeedWaterRand","Water Speed Random",0,15,"Check");

      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"Damage", "Damage", 0, 16, "Text","8;-9999.0000:9999.0000");
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"DamageRand","Damage Random",0,17,"Check");

      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"Score", "Score", 0, 18, "Text","8;-9999.0000:9999.0000");
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"ScoreApply", "Score Application", 0, 19, "Select",ApplyList);
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"ScoreRand","Score Random",0,20,"Check");
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"MinWave", "Minimum Wave", 0, 21, "Text","3;0:15");
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"MaxWave", "Maximum Wave", 0, 22, "Text","3;0:15");
      PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"SaveSettings", "Save Settings!!!!!!",0,23,"Check");
      if( moindex1 > -1 )
        PlayInfo.AddSetting("Monster Override:" $ class'MMWebServerMonsterOverrideTemp'.default.MonsterClass,"DeleteSettings", "Delete Settings!!!",0,24,"Check");
    }

  PlayInfo.PopClass();

  if( MM.default.bUseClan )
    {
      PlayInfo.AddClass(class'MMClanConfig');

      PlayInfo.AddSetting("Monster Manager Clan", "bAllowPlayerRejoin", "Allow Players to Rejoin", 1, 10, "Check");
      PlayInfo.AddSetting("Monster Manager Clan", "bReplenishSuper", "Replenish Superweapons", 1, 10, "Check");
      PlayInfo.AddSetting("Monster Manager Clan", "ClanName0", "Clan Allow join", 0,1, "Text", "15",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "ClanName1", "Clan Allow join", 0,1, "Text", "15",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "ClanName2", "Clan Allow join", 0,1, "Text", "15",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "ClanName3", "Clan Allow join", 0,1, "Text", "15",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "ClanName4", "Clan Allow join", 0,1, "Text", "15",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "ClanName5", "Clan Allow join", 0,1, "Text", "15",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "ClanName6", "Clan Allow join", 0,1, "Text", "15",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "ClanName7", "Clan Allow join", 0,1, "Text", "15",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "ClanName8", "Clan Allow join", 0,1, "Text", "15",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "ClanName9", "Clan Allow join", 0,1, "Text", "15",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "Donator0",  "Player Allow join", 0,1, "Text", "30",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "Donator1",  "Player Allow join", 0,1, "Text", "30",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "Donator2",  "Player Allow join", 0,1, "Text", "30",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "Donator3",  "Player Allow join", 0,1, "Text", "30",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "Donator4",  "Player Allow join", 0,1, "Text", "30",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "Donator5",  "Player Allow join", 0,1, "Text", "30",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "Donator6",  "Player Allow join", 0,1, "Text", "30",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "Donator7",  "Player Allow join", 0,1, "Text", "30",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "Donator8",  "Player Allow join", 0,1, "Text", "30",, True,True);
      PlayInfo.AddSetting("Monster Manager Clan", "Donator9",  "Player Allow join", 0,1, "Text", "30",, True,True);

      PlayInfo.PopClass();
    }
}

defaultproperties
{
}
