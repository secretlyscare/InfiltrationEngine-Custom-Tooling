local module = {}
export type DebugMission = Folder & {
	Props: Folder,
	Geometry: Folder
}
export type ShuffleTagResult = {[string]: {ShuffleTargets: {BasePart}, PartCollections: {BasePart}}}
function module.GetAllPartCollections(DebugMission: DebugMission)
	local collections = {}
	for i, v in DebugMission.Props:QueryDescendants("BasePart") do
		if v.Name == "PartCollection" then
			table.insert(collections, v)
		end
	end
	return collections
end

function module.GetAllShuffleTargets(DebugMission: DebugMission)
	local collections = {}
	for i, v in DebugMission.Props:QueryDescendants("BasePart") do
		if v.Name == "ShuffleTarget" then
			table.insert(collections, v)
		end
	end
	if workspace:FindFirstChild("ShuffleTargetRendering") and workspace.ShuffleTargetRendering:FindFirstChild("WorldModel") and workspace.ShuffleTargetRendering.WorldModel:FindFirstChild("_ShuffleTargetRender") then
		for i, v in workspace.ShuffleTargetRendering.WorldModel:FindFirstChild("_ShuffleTargetRender"):QueryDescendants("BasePart") do
			if v.Name == "ShuffleTarget" then
				table.insert(collections, v)
			end
		end
		
	end
	return collections
end

function module.SetAllTargetTransparency(DebugMission, transparency: number)
	for _, v in module.GetAllShuffleTargets(DebugMission) do
		v.Transparency = transparency
	end
end

function module.GetPartCollections(DebugMission: DebugMission, ShuffleTarget: string)
	local collections = {}
	for i, v in module.GetAllPartCollections(DebugMission) do
		if v:GetAttribute("ShuffleTarget") ~= ShuffleTarget then continue end
		table.insert(collections, v)
	end
	return collections
end
function module.GetShuffleTargets(DebugMission: DebugMission, ShuffleTag: string)
	local collections = {}
	for i, v in module.GetAllShuffleTargets() do
		if v:GetAttribute("ShuffleTarget") ~= ShuffleTag then continue end
		table.insert(collections, v)
	end
	return collections
end

function module.GetShuffleTags(DebugMission: DebugMission): ShuffleTagResult
	local PartCollections = module.GetAllPartCollections(DebugMission)
	local ShuffleTargets = module.GetAllShuffleTargets(DebugMission)
	local tags = {}
	for i, v in ShuffleTargets do
		local tag = v:GetAttribute("ShuffleTag")
		local ResolvePriority = tostring(v:GetAttribute("ResolvePriority") or 0)
		if not tags[ResolvePriority] then
			tags[ResolvePriority] = {}
		end
		if not tags[ResolvePriority][tag] then
			tags[ResolvePriority][tag] = {ShuffleTargets = {v}, PartCollections = module.GetPartCollections(DebugMission, tag)}
		else
			table.insert(tags[ResolvePriority][tag].ShuffleTargets, v)
		end
	end
	return tags
end

function module.GetPartsInBounds(DebugMission: DebugMission, self: BasePart)
	local overlapParams = OverlapParams.new()
	overlapParams.FilterDescendantsInstances = DebugMission:GetDescendants()
	overlapParams.FilterType = Enum.RaycastFilterType.Include
	local PartsInBounds = workspace:GetPartsInPart(self, overlapParams)
	return PartsInBounds
end

return module
