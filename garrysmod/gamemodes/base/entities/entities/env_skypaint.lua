
AddCSLuaFile()

ENT.Type = "point"
ENT.DisableDuplicator = true

--
-- Make this entity always networked
--
function ENT:UpdateTransmitState() return TRANSMIT_ALWAYS end

-- Helper to reduce copy paste of the key names
local function _EDIT_GEN( keyName, editType, category, title, order, extra )
	local base = { KeyName = keyName, Edit = { type = editType, category = category, order = order, title = title } }
	if ( extra ) then table.Merge( base.Edit, extra ) end
	return base
end

--
-- Networked / Saved Data
--
function ENT:SetupDataTables()

	local cat = "Main"
	self:NetworkVar( "Vector", 0, "TopColor",		_EDIT_GEN( "topcolor", "VectorColor", cat, "Top Color", 1 ) )
	self:NetworkVar( "Vector", 1, "BottomColor",	_EDIT_GEN( "bottomcolor", "VectorColor", cat, "Bottom Color", 2 ) )
	self:NetworkVar( "Float", 0, "FadeBias",		_EDIT_GEN( "fadebias", "Float", cat, "Fade Bias", 3, { min = 0, max = 1 } ) )
	self:NetworkVar( "Float", 1, "HDRScale",		_EDIT_GEN( "hdrscale", "Float", cat, "HDR Scale", 4, { min = 0, max = 1 } ) )

	cat = "Sun Glow"
	self:NetworkVar( "Float", 4, "SunSize",			_EDIT_GEN( "sunsize", "Float", cat, "Sun Glow Size", nil, { min = 0, max = 10 } ) )
	self:NetworkVar( "Vector", 2, "SunNormal",		{ KeyName = "sunnormal" } ) -- No editing this - it's for coders only
	self:NetworkVar( "Vector", 3, "SunColor",		_EDIT_GEN( "suncolor", "VectorColor", cat, "Sun Glow Color" ) )

	cat = "Dusk"
	self:NetworkVar( "Float", 2, "DuskScale",		_EDIT_GEN( "duskscale", "Float", cat, "Dusk Scale", nil, { min = 0, max = 1 } ) )
	self:NetworkVar( "Float", 3, "DuskIntensity",	_EDIT_GEN( "duskintensity", "Float", cat, "Dusk Intensity", nil, { min = 0, max = 10 } ) )
	self:NetworkVar( "Vector", 4, "DuskColor",		_EDIT_GEN( "duskcolor", "VectorColor", cat, "Dusk Color" ) )

	cat = "Stars/Clouds"
	self:NetworkVar( "Bool", 0, "DrawStars",		_EDIT_GEN( "drawstars", "Boolean", cat, "Draw Stars", 10 ) )
	self:NetworkVar( "String", 0, "StarTexture",	_EDIT_GEN( "startexture", "Texture", cat, "Star Texture", 11 ) )

	self:NetworkVar( "Int", 0, "StarLayers",		_EDIT_GEN( "starlayers", "Int", cat, "Star Layers", 12, { min = 1, max = 3 } ) )
	self:NetworkVarElement( "Angle", 0, "p", "StarScale",	_EDIT_GEN( "starscale", "Float", cat, "Star Scale", 13, { min = 0, max = 5 } ) )
	self:NetworkVarElement( "Angle", 0, "y", "StarFade",	_EDIT_GEN( "starfade", "Float", cat, "Star Fade", 14, { min = 0, max = 5 } ) )
	self:NetworkVarElement( "Angle", 0, "r", "StarSpeed",	_EDIT_GEN( "starspeed", "Float", cat, "Star Speeds", 15, { min = 0, max = 2 } ) )

	--
	-- Entity defaults
	--
	if ( SERVER ) then

		self:SetTopColor( Vector( 0.2, 0.5, 1.0 ) )
		self:SetBottomColor( Vector( 0.8, 1.0, 1.0 ) )
		self:SetFadeBias( 1 )

		self:SetSunNormal( Vector( 0.4, 0.0, 0.01 ) )
		self:SetSunColor( Vector( 0.2, 0.1, 0.0 ) )
		self:SetSunSize( 2.0 )

		self:SetDuskColor( Vector( 1.0, 0.2, 0.0 ) )
		self:SetDuskScale( 1 )
		self:SetDuskIntensity( 1 )

		self:SetDrawStars( true )
		self:SetStarLayers( 1 )
		self:SetStarSpeed( 0.01 )
		self:SetStarScale( 0.5 )
		self:SetStarFade( 1.5 )
		self:SetStarTexture( "skybox/starfield" )

		self:SetHDRScale( 0.66 )

	end

end

function ENT:Initialize()
end

if ( SERVER ) then

	function ENT:KeyValue( key, value )

		if ( self:SetNetworkKeyValue( key, value ) ) then
			return
		end

		-- TODO: sunposmethod
		-- 		0 : "Custom - Use the Sun Normal to position the sun"
		--		1 : "Automatic - Find a env_sun entity and use that"

	end


	function ENT:AcceptInput( name, activator, caller, data )

		if ( self:SetNetworkVarsFromMapInput( name, data ) ) then
			return true -- Accept the input so the there are no warnings in console with developer 2
		end

	end

end

function ENT:Think()

	--
	-- Find an env_sun - if we don't already have one.
	--
	if ( SERVER && self.EnvSun == nil ) then

		-- so this closure only gets called once - even if it fails
		self.EnvSun = false

		local sunlist = ents.FindByClass( "env_sun" )
		if ( #sunlist > 0 ) then
			self.EnvSun = sunlist[1]
		end

	end

	--
	-- If we have a sun - force our sun normal to its value
	--
	if ( SERVER && IsValid( self.EnvSun ) ) then

		local vec = self.EnvSun:GetInternalVariable( "m_vDirection" )

		if ( isvector( vec ) ) then
			self:SetSunNormal( vec )
		end

	end

	--
	-- Become the active sky again if we're not already
	--
	if ( CLIENT && g_SkyPaint != self && !IsValid( g_SkyPaint ) ) then

		g_SkyPaint = self

	end

end

--
-- To prevent server insanity - only let admins edit the sky.
--
function ENT:CanEditVariables( ply )

	return ply:IsAdmin() || game.SinglePlayer()

end
