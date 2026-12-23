--!nonstrict
-- ⌘-click on a web link loads it in the browser block already on screen in
-- that tab, instead of opening another one beside the pane. ⇧⌘-click loads it
-- in a new tab of that block, keeping the page that was open.
--
-- Left to Tern: tabs with no browser block, ⌥⌘-click (the default browser), the
-- link menu (its items hold no modifiers), and GitHub pages Tern draws as
-- GitHub blocks.

local function is_github_block(url: string, cx: WindowCx): boolean
	local page = string.match(url, "^https?://github%.com/[^/]+/[^/]+/(%a+)")
	return (page == "pull" or page == "pulls" or page == "issues" or page == "actions")
		and cx.settings:get("github_links") == true
end

tern.route.link(function(link, cx)
	local mods = link.mods
	if not mods.cmd or mods.alt or mods.ctrl then
		return nil
	end
	if link.pane == nil or not string.match(link.url, "^https?://") then
		return nil
	end
	if cx.settings:get("link_target") == "Browser" or is_github_block(link.url, cx) then
		return nil
	end

	local tab = cx.session:tab_of(link.pane)
	local here: { [number]: boolean } = {}
	for _, pane in cx.session:panes() do
		if pane.kind == "browser" and pane.tab == tab and not pane.parked then
			here[pane.pane] = true
		end
	end
	if next(here) == nil then
		return nil
	end

	cx.browser:call({ op = "blocks" }):next(function(found, _, cx)
		-- A docked block wins over a floating one. Pages an agent drives and
		-- hidden ones (stashed, covered) are left alone.
		local target: number? = nil
		for _, b in if found and found.ok then found.ok.blocks else {} do
			if here[b.block] and b.shown and not b.driven then
				if b.owner == nil then
					target = b.block
					break
				end
				target = target or b.block
			end
		end
		if target == nil then
			cx:open(link.url)
			return
		end
		local block = target
		if mods.shift then
			-- Acts on the focused block, and shows the tab `goto` then loads.
			cx.layout:focus(block)
			cx:action("browser.new_tab")
		end
		cx.browser:call({ op = "goto", block = block, url = link.url }):next(function(went, _, cx)
			if went and went.ok then
				cx.layout:focus(block)
			else
				cx:open(link.url)
			end
		end)
	end)
	return { handled = true }
end)
