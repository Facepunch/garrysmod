
AddCSLuaFile()

-- Position frames so that they do not cover each other on creation (or try to)
local function PositionFrame( window )
	local numPnls = 0
	for k, w in pairs( g_ContextMenu:GetChildren() ) do
		if ( w._EditEntity ) then
			numPnls = numPnls + 1
		end
	end

	window:Center()
	window:SetX( math.min( 50 + numPnls * 50, ScrW() - 50 - window:GetWide() ) )
end

properties.Add( "editentity", {
	MenuLabel = "#entedit",
	Order = 90001,
	PrependSpacer = true,
	MenuIcon = "icon16/pencil.png",

	Filter = function( self, ent, ply )

		if ( !IsValid( ent ) ) then return false end
		if ( !ent.Editable ) then return false end
		if ( !gamemode.Call( "CanProperty", ply, "editentity", ent ) ) then return false end

		return true

	end,

	Action = function( self, ent )

		if ( !IsValid( ent ) ) then return end

		-- If there's one already open for this entity, do not make a new one
		for k, w in pairs( g_ContextMenu:GetChildren() ) do
			if ( w._EditEntity == ent ) then
				PositionFrame( w ) -- Gives iiusion that the old one was removed, and a new one created
				return
			end
		end

		local printName = ent.PrintName

		if ( !isstring( printName ) ) then
			printName = ent:GetClass()
		end

		printName = language.GetPhrase( printName )
		printName = string.format( "%s [%d]", printName, ent:EntIndex() )

		local window = g_ContextMenu:Add( "DFrame" )
		window:SetSize( math.min( 400, ScrW() / 5 ), math.min( 500, ScrH() / 2 ) )
		window:SetTitle( printName )
		PositionFrame( window )
		window:SetSizable( true )
		window._EditEntity = ent

		local control = window:Add( "DEntityProperties" )
		control:SetEntity( ent )
		control:Dock( FILL )

		control.OnEntityLost = function()

			window:Remove()

		end

	end
} )
