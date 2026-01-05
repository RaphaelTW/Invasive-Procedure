-- Ativa o depurador se a variável de ambiente estiver definida
if os.getenv "LOCAL_LUA_DEBUGGER_VSCODE" == "1" then
    local lldebugger = require "lldebugger"
    lldebugger.start()
    local run = love.run
    function love.run(...)
        local f = lldebugger.call(run, false, ...)
        return function(...) return lldebugger.call(f, false, ...) end
    end
end

-- =========================
-- WINDOW
-- =========================
local W, H = 800, 600

-- =========================
-- HELPERS
-- =========================
local function clamp(v,a,b) return math.max(a,math.min(b,v)) end
local function overlap(a,b)
    return a.x < b.x+b.w and b.x < a.x+a.w and
           a.y < b.y+b.h and b.y < a.y+a.h
end

-- =========================
-- PLAYER
-- =========================
local player = {
    x=120,y=300,w=32,h=48,
    standH=48,crouchH=32,
    vx=0,vy=0,
    speed=200,gravity=1000,jump=-620,
    grounded=false,dir=1,
    hp=5,maxHp=5,
    inv=0,
    attacking=false,attackT=0,attackCD=0,attackHit=false,
    crouch=false,defend=false
}

-- =========================
-- PLATFORMS
-- =========================
local platforms = {
    {x=0,y=550,w=800,h=50},
    {x=100,y=420,w=200,h=20},
    {x=500,y=420,w=200,h=20},
    {x=300,y=260,w=200,h=20}
}

-- =========================
-- ENEMIES
-- =========================
local enemies = {
    {x=600,y=502,w=32,h=48,hp=4,maxHp=4,dir=-1,speed=70,range=140,start=600,atk=0,vy=0,jump=-420,grounded=false},
    {x=160,y=372,w=32,h=48,hp=3,maxHp=3,dir=1,speed=60,range=90,start=160,atk=0,vy=0,jump=-380,grounded=false,isShooter=true,shootCD=0}
}

local projectiles = {}

-- Estado do jogo: "title", "playing", "gameover"
local gameState = "title"

local function resetGame()
    -- reset player
    player.x = 120; player.y = 300; player.vx = 0; player.vy = 0
    player.h = player.standH
    player.hp = player.maxHp
    player.inv = 0
    player.attacking = false; player.attackT = 0; player.attackCD = 0; player.attackHit = false
    player.crouch = false; player.defend = false; player.grounded = false

    -- reset enemies
    enemies = {
        {x=600,y=502,w=32,h=48,hp=4,maxHp=4,dir=-1,speed=70,range=140,start=600,atk=0,vy=0,jump=-420,grounded=false},
        {x=160,y=372,w=32,h=48,hp=3,maxHp=3,dir=1,speed=60,range=90,start=160,atk=0,vy=0,jump=-380,grounded=false,isShooter=true,shootCD=0}
    }

    projectiles = {}
end

-- =========================
-- ATTACK RECT
-- =========================
local function swordRect()
    local w,h = 26,30
    local x = player.dir==1 and (player.x+player.w) or (player.x-w)
    local y = player.y + player.h/2 - h/2
    return {x=x,y=y,w=w,h=h}
end

-- =========================
-- HEART DRAW
-- =========================
local function drawHeart(x,y)
    love.graphics.setColor(1,0,0)
    love.graphics.polygon("fill",
        x+6,y+12,
        x,y+6,
        x+3,y,
        x+6,y+4,
        x+9,y,
        x+12,y+6
    )
end

local function drawHearts(x,y,hp,max)
    for i=1,max do
        if i<=hp then drawHeart(x+(i-1)*16,y)
        else
            love.graphics.setColor(0.3,0.3,0.3)
            love.graphics.rectangle("line",x+(i-1)*16,y+3,12,8)
        end
    end
    love.graphics.setColor(1,1,1)
end

-- =========================
-- LOVE LOAD
-- =========================
function love.load()
    love.window.setMode(W,H)
    love.window.setTitle("Mini Metroidvania")
    gameState = "title"
end

-- =========================
-- LOVE UPDATE
-- =========================
function love.update(dt)
    -- Não atualizar lógica do jogo fora do modo playing
    if gameState ~= "playing" then return end

    -- Timers
    if player.inv>0 then player.inv=player.inv-dt end
    if player.attackCD>0 then player.attackCD=player.attackCD-dt end

    -- Input
    local l = love.keyboard.isDown("left","a")
    local r = love.keyboard.isDown("right","d")
    player.crouch = love.keyboard.isDown("down","s") and player.grounded
    player.defend = love.keyboard.isDown("c","lctrl")

    player.vx = (l and -1 or r and 1 or 0) * player.speed
    if player.vx~=0 then player.dir = player.vx>0 and 1 or -1 end

    -- Gravity
    player.vy = player.vy + player.gravity*dt

    -- Height adjust (preserva topo ao agachar)
    local oldH = player.h
    player.h = player.crouch and player.crouchH or player.standH
    player.y = player.y + (oldH - player.h)

    -- Move X
    player.x = player.x + player.vx*dt
    for _,p in ipairs(platforms) do
        if overlap(player,p) then
            if player.vx>0 then player.x=p.x-player.w else player.x=p.x+p.w end
        end
    end

    -- Move Y
    player.grounded=false
    player.y = player.y + player.vy*dt
    for _,p in ipairs(platforms) do
        if overlap(player,p) then
            if player.vy>0 then
                player.y=p.y-player.h
                player.vy=0
                player.grounded=true
            else
                player.y=p.y+p.h
                player.vy=0
            end
        end
    end

    -- Attack timer
    if player.attacking then
        player.attackT = player.attackT - dt
        if player.attackT<=0 then player.attacking=false end
    end

    -- Enemies
    for i=#enemies,1,-1 do
        local e = enemies[i]

        -- Patrol horizontal
        e.x = e.x + e.speed*e.dir*dt
        if math.abs(e.x-e.start)>e.range then e.dir=-e.dir end
        if e.atk>0 then e.atk=e.atk-dt end
        if e.shootCD and e.shootCD>0 then e.shootCD = e.shootCD - dt end

        -- Enemy gravity and Y movement
        e.vy = (e.vy or 0) + player.gravity*dt
        e.y = e.y + e.vy*dt
        e.grounded = false
        for _,p in ipairs(platforms) do
            if overlap(e,p) then
                if e.vy>0 then
                    e.y = p.y - e.h
                    e.vy = 0
                    e.grounded = true
                else
                    e.y = p.y + p.h
                    e.vy = 0
                end
            end
        end

        -- If player is above, try jump to reach (procura o jogador verticalmente)
        if player.y + player.h < e.y - 8 and e.grounded then
            e.vy = e.jump
            e.grounded = false
        end

        -- Player sword hit
        if player.attacking and not player.attackHit then
            local s = swordRect()
            if overlap(s,e) then
                e.hp = e.hp - 1
                player.attackHit = true
                if e.hp<=0 then table.remove(enemies,i) end
            end
        end

        -- Shooter enemy: cria projéteis quando próximo horizontalmente
        if e.isShooter and e.shootCD<=0 then
            local distX = math.abs((player.x+player.w*0.5)-(e.x+e.w*0.5))
            if distX < 420 and math.random() < 0.02 then
                local dir = (player.x+player.w*0.5 > e.x+e.w*0.5) and 1 or -1
                local proj = {x = e.x + e.w*0.5 + dir*10, y = e.y + e.h*0.4, w=10, h=8, vx = dir*260}
                table.insert(projectiles, proj)
                e.shootCD = 1.6
            end
        end

        -- Enemy contact damage
        if overlap(player,e) and player.inv<=0 and e.atk<=0 then
            if not player.defend and not player.crouch then
                player.hp = player.hp - 1
                player.inv = 1
                player.vy = -200
                player.vx = (player.x<e.x and -200 or 200)
            else
                player.inv = 0.3
            end
            e.atk = 1
        end
    end

    -- Update projectiles
    for i=#projectiles,1,-1 do
        local p = projectiles[i]
        p.x = p.x + p.vx*dt
        -- colisão com jogador
        if overlap(p, player) then
            -- se o jogador estiver agachado ou defendendo, projétil não causa dano
            if player.crouch or player.defend then
                table.remove(projectiles, i)
            else
                if player.inv<=0 then
                    player.hp = player.hp - 1
                    player.inv = 1
                end
                table.remove(projectiles, i)
            end
        elseif p.x < -50 or p.x > W+50 then
            table.remove(projectiles, i)
        end
    end

    -- Bounds
    player.x = clamp(player.x,0,W-player.w)
    if player.y>H then player.hp=0 end

    -- Checar fim de jogo
    if player.hp<=0 then
        gameState = "gameover"
    end
end

-- =========================
-- INPUT
-- =========================
function love.keypressed(k)
    -- State handling
    if gameState == "title" then
        if k=="z" or k=="return" or k=="space" then
            resetGame()
            gameState = "playing"
        end
        return
    end

    if gameState == "gameover" then
        if k=="r" then
            gameState = "title"
        elseif k=="z" or k=="return" then
            resetGame()
            gameState = "playing"
        end
        return
    end

    -- Playing inputs
    if k=="z" and player.grounded and not player.crouch then
        player.vy = player.jump
        player.grounded=false
    end
    if k=="x" and player.attackCD<=0 then
        player.attacking=true
        player.attackT=0.25
        player.attackCD=0.4
        player.attackHit=false
    end
end

-- =========================
-- DRAW
-- =========================
function love.draw()
    love.graphics.clear(0.05,0.05,0.1)

    -- Platforms
    love.graphics.setColor(0.3,0.3,0.4)
    for _,p in ipairs(platforms) do
        love.graphics.rectangle("fill",p.x,p.y,p.w,p.h)
    end

    -- Projectiles
    for _,pr in ipairs(projectiles) do
        love.graphics.setColor(0.6,0.2,0.8)
        love.graphics.rectangle("fill", pr.x, pr.y, pr.w, pr.h)
    end

    -- Enemies
    for _,e in ipairs(enemies) do
        if e.isShooter then love.graphics.setColor(0.6,0.3,0.7) else love.graphics.setColor(0.8,0.2,0.2) end
        love.graphics.rectangle("fill",e.x,e.y,e.w,e.h)
        drawHearts(e.x,e.y-16,e.hp,e.maxHp)
    end

    -- Player
    if not (player.inv>0 and math.floor(love.timer.getTime()*10)%2==0) then
        love.graphics.setColor(0.2,0.6,1)
        love.graphics.rectangle("fill",player.x,player.y,player.w,player.h)
    end

    -- Sword
    if player.attacking then
        local s = swordRect()
        love.graphics.setColor(1,0.9,0.3)
        love.graphics.rectangle("fill",s.x,s.y,s.w,s.h)
    end

    -- HUD
    love.graphics.setColor(1,1,1)
    drawHearts(10,10,player.hp,player.maxHp)

    -- Controles visíveis
    love.graphics.setColor(1,1,1)
    love.graphics.print("CONTROLES:", 10, 34)
    love.graphics.print("←/A  →/D : MOVER    Z: PULAR    X: ATACAR", 10, 50)
    love.graphics.print("DOWN/S: AGACHAR    C / LCTRL: DEFENDER    R: REINICIAR (quando morrer)", 10, 66)
    if gameState == "title" then
        love.graphics.setColor(1,1,1)
        love.graphics.printf("MINI METROIDVANIA",0,180,W,"center")
        love.graphics.printf("Pressione Z / ENTER / ESPAÇO para iniciar",0,220,W,"center")
    elseif gameState == "gameover" then
        love.graphics.setColor(1,0,0)
        love.graphics.printf("GAME OVER",0,220,W,"center")
        love.graphics.setColor(1,1,1)
        love.graphics.printf("Pressione R para voltar ao menu ou Z para reiniciar",0,260,W,"center")
    end
end
