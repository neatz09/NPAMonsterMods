class MMWebServerWaveTemp extends Info config(NPAMonsterManager);

var config int InitialWave;
var config int FinalWave;
var config int WaveNum;
var config byte WaveMaxMonsters;
var config byte WaveMonsterInitCount;
var config byte WaveMonstersPerPlayer;
var config byte WaveDuration;
var config float WaveDifficulty;
var config string WaveName;
var config string Fallback;
var config string Monster00;
var config string Monster01;
var config string Monster02;
var config string Monster03;
var config string Monster04;
var config string Monster05;
var config string Monster06;
var config string Monster07;
var config string Monster08;
var config string Monster09;
var config string Monster10;
var config string Monster11;
var config string Monster12;
var config string Monster13;
var config string Monster14;
var config string Monster15;
var config string Monster16;
var config string Monster17;
var config string Monster18;
var config string Monster19;
var config string Monster20;
var config string Monster21;
var config string Monster22;
var config string Monster23;
var config string Monster24;
var config string Monster25;
var config string Monster26;
var config string Monster27;
var config string Monster28;
var config string Monster29;
var config string Monster30;
var config string Monster31;
var config string Monster32;
var config string Monster33;
var config string Monster34;
var config string Monster35;
var config string Monster36;
var config string Monster37;
var config string Monster38;
var config string Monster39;
var config string Monster40;
var config string Monster41;
var config string Monster42;
var config string Monster43;
var config string Monster44;
var config string Monster45;
var config string Monster46;
var config string Monster47;
var config string Monster48;
var config string Monster49;

var config int Weight00;
var config int Weight01;
var config int Weight02;
var config int Weight03;
var config int Weight04;
var config int Weight05;
var config int Weight06;
var config int Weight07;
var config int Weight08;
var config int Weight09;
var config int Weight10;
var config int Weight11;
var config int Weight12;
var config int Weight13;
var config int Weight14;
var config int Weight15;
var config int Weight16;
var config int Weight17;
var config int Weight18;
var config int Weight19;
var config int Weight20;
var config int Weight21;
var config int Weight22;
var config int Weight23;
var config int Weight24;
var config int Weight25;
var config int Weight26;
var config int Weight27;
var config int Weight28;
var config int Weight29;
var config int Weight30;
var config int Weight31;
var config int Weight32;
var config int Weight33;
var config int Weight34;
var config int Weight35;
var config int Weight36;
var config int Weight37;
var config int Weight38;
var config int Weight39;
var config int Weight40;
var config int Weight41;
var config int Weight42;
var config int Weight43;
var config int Weight44;
var config int Weight45;
var config int Weight46;
var config int Weight47;
var config int Weight48;
var config int Weight49;

var int PrevWaveNum;

static event string GetDescriptionText (string PropName)
{
  local string s;

  s = PropName;
  if( InStr(s,"Monster")>-1 )
    s = "Monster";
  if( InStr(s,"Weight")>-1 )
    s = "Weight";

  switch (s)
  {
    case "WaveNum" : return "Which wave to edit (press REFRESH to update!)";
	case "Fallback" : return "Fallback Monster";
    case "WaveMaxMonsters" : return "Number of simultaneous monsters";
    case "WaveMonsterInitCount" : return "Initial monster count (1 player monster count)";
    case "WaveMonstersPerPlayer" : return "Additional monsters per player";
    case "WaveDuration" : return "Time length of the wave";
    case "WaveDifficulty" : return "How difficult is the wave";
    case "Monster" : return "Pick a Monster";
    case "Weight" : return "Increase the probability of this monster spawning";
    case "InitialWave" : return "First Wave to use in game";
    case "FinalWave" : return "Last Wave to use in game";
    default : return "Pick a Monster";
  }
  return Super.GetDescriptionText(PropName);
}

defaultproperties
{
	FinalWave=10
	Fallback="DoomMonsterPackv3.LostSoul"
	Monster00="TonysMonstersV4.GhostLordFleshbinder"
	Monster01="BloodMonstersv1.Blood_Spider"
	Monster02="BloodMonstersv1.Blood_FlameGuy"
	Monster03="PokemonMonsterPack1v1.Pikachu"
	Monster04="Quake4Monstersv1.Q4Gladiator"
	Monster05="DukeNukemMonstersv2.Duke_Duke"
	Monster06="satoreMonsterPackv115.SMPNaliCow"
	Monster07="QuakeMonstersv2.Tarbaby"
	Monster08="BloodMonstersv1.Blood_Gargoyle"
	Monster09="ReverseMonsters.BigFly"
	Monster10="HalfLife1MonsterPackv2.Voltigore"
	Monster11="DoomMonsterPackv3.HellKnight_Dark"
	Weight00=1
	Weight01=1
	Weight02=1
	Weight03=1
	Weight04=1
	Weight05=1
	Weight06=1
	Weight07=1
	Weight08=1
	Weight09=1
	Weight10=1
	Weight11=1
	Weight14=1
	Weight15=1
	PrevWaveNum=-1
}
