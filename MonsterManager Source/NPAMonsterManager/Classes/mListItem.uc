class mListItem extends Object;

var mListItem 	Next;
var mListItem	Prev;

var MMMonsterOverride.MonsterOverride MonsterData;
var MMMonsters.MonsterInfo MonsterInfo;

function AddElement(mListItem NewElement)
{
	local mListItem TempItem;

	for (TempItem = self; TempItem.Next != None; TempItem = TempItem.Next);

	TempItem.Next = NewElement;
	NewElement.Prev = TempItem;
	NewElement.Next = None;
}

defaultproperties
{
}
