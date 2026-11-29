local GroupService = game:GetService("GroupService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CommunityMembership = { GroupId = 34886490 }
local flag = false

function CommunityMembership.RequestMembershipCheck()
	ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Info"):FireServer("RefreshGroupMembership")
end

function CommunityMembership.PromptJoin()
	if flag then
		return nil
	end

	flag = true
	local success, result = pcall(GroupService.PromptJoinAsync, GroupService, CommunityMembership.GroupId)
	flag = false

	if not success then
		return nil
	end

	if result == Enum.GroupMembershipStatus.Joined or result == Enum.GroupMembershipStatus.AlreadyMember then
		CommunityMembership.RequestMembershipCheck()
	end

	return result
end

return CommunityMembership