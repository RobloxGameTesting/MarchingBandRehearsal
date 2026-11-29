for _, audioAnalyzer in script.Parent:GetChildren() do
	if not audioAnalyzer:IsA("AudioAnalyzer") then
		continue
	end

	local script = audioAnalyzer:FindFirstChildWhichIsA("Script")
	script.Enabled = false
	wait(1)
	local script_2 = audioAnalyzer:FindFirstChildWhichIsA("Script")
	script_2.Enabled = true
end