local M = {}

function M:peek(job)
	local cache = ya.file_cache(job)
	if not cache then
		return
	end
	cache = Url(string.format("%s-%dx%d-%d", tostring(cache), job.area.w, job.area.h, job.skip))
	if not fs.cha(cache) then
		local output, err = Command("mdd")
			:arg({
				"--render", tostring(cache),
				"--cols", tostring(job.area.w),
				"--rows", tostring(job.area.h),
				"--scroll", tostring(job.skip),
				tostring(job.file.path),
			})
			:output()
		if not output then
			return ya.preview_widget(job, Err("Failed to start `mdd`, error: %s", err))
		elseif not output.status.success then
			return ya.preview_widget(job, Err("mdd failed: %s", output.stderr))
		end
		local scroll = tonumber(output.stdout:match("^(%d+)"))
		if scroll and scroll < job.skip then
			fs.remove("file", cache)
			return ya.emit("peek", { scroll, only_if = job.file.url, upper_bound = true })
		end
	end
	local _, err = ya.image_show(cache, job.area)
	ya.preview_widget(job, err)
end

function M:seek(job)
	local h = cx.active.current.hovered
	if not h or h.url ~= job.file.url then
		return
	end
	local sign = job.units < 0 and -1 or 1
	local step = sign * math.max(1, math.floor(math.abs(job.units) * job.area.h / 10))
	ya.emit("peek", { math.max(0, cx.active.preview.skip + step), only_if = job.file.url })
end

return M