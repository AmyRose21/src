-- Saved by UniversalSynSaveInstance (Join to Copy Games) https://discord.gg/wx4ThpAsmw

local v0 = {};
v0.setProducts = function(v1, v2, v3, v4, _, _, _, _) --[[ Line: 4 ]] --[[ Name: setProducts ]]
    -- upvalues: v0 (copy)
    local v9 = {
        ["5"] = 1885234482, 
        ["10"] = 1885234947, 
        ["25"] = 1885235423, 
        ["50"] = 1885235706, 
        ["100"] = 1885236046, 
        ["250"] = 1885236648, 
        ["500"] = 1885238892, 
        ["1000"] = 1885239301, 
        ["2000"] = 2172913317, 
        ["5000"] = 2172934920
    };
    local v10 = {};
    for v11, v12 in pairs(v9) do
        v10[v12] = function(_, v14) --[[ Line: 37 ]]
            -- upvalues: v1 (copy), v3 (copy), v5 (copy), v11 (copy)
            if v14 ~= nil then
                local l_v1_OrderedDataStore_0 = v1:GetOrderedDataStore(v3.Value);
--                v5:IncrementAsync(v14.UserId, (tonumber(v11)));
                l_v1_OrderedDataStore_0:IncrementAsync(v14.UserId, (tonumber(v11)));
            end;
        end;
    end;
    v2.ProcessReceipt = function(v16) --[[ Line: 54 ]] --[[ Name: processReceipt ]]
        -- upvalues: v4 (copy), v10 (copy)
        local l_PlayerId_0 = v16.PlayerId;
        local l_ProductId_0 = v16.ProductId;
        local l_v4_PlayerByUserId_0 = v4:GetPlayerByUserId(l_PlayerId_0);
        if l_v4_PlayerByUserId_0 then
            local v20 = v10[l_ProductId_0];
            local l_status_0, l_result_0 = pcall(v20, v16, l_v4_PlayerByUserId_0);
            if l_status_0 then
                warn("product successfully bought!");
                return Enum.ProductPurchaseDecision.PurchaseGranted;
            else
                warn("failed to process receipt:", v16, l_result_0);
                return Enum.ProductPurchaseDecision.NotProcessedYet;
            end;
        else
            return;
        end;
    end;
    v0.requestProducts = function() --[[ Line: 99 ]] --[[ Name: requestProducts ]]
        -- upvalues: v9 (copy)
        return v9;
    end;
end;
v0.updateLeaderboard = function(_, v24, _, v26, _, v28, v29) --[[ Line: 107 ]] --[[ Name: updateLeaderboard ]]
    -- upvalues: v0 (copy)
    print("leaderboard updated!");
    for _, v31 in pairs(v24:GetChildren()) do
        if v31.ClassName == "Frame" and v31.Name ~= "template" then
            v31:Destroy();
        end;
    end;
    --for _, v33 in pairs(v25:GetChildren()) do
    --    if v33.ClassName == "Frame" and v33.Name ~= "template" then
    --        v33:Destroy();
    --    end;
    --end;
    local l_status_1, l_result_1 = pcall(function() --[[ Line: 135 ]]
        local l_v26_SortedAsync_0 = v26:GetSortedAsync(false, 13);
        local l_l_v26_SortedAsync_0_CurrentPage_0 = l_v26_SortedAsync_0:GetCurrentPage();
        v0.setLeaderboard(nil, v29, v24, l_v26_SortedAsync_0, l_l_v26_SortedAsync_0_CurrentPage_0, v28);
    end);
    if not l_status_1 then
        warn("error: " .. l_result_1);
    end;
end;
v0.setLeaderboard = function(_, v41, v42, _, v44, v45) --[[ Line: 162 ]] --[[ Name: setLeaderboard ]]
    for v46, v47 in ipairs(v44) do
        local l_v45_NameFromUserIdAsync_0 = v45:GetNameFromUserIdAsync(v47.key);
        local l_value_0 = v47.value;
        local v50 = v41:Clone();
        v50.Visible = true;
        v50.Name = l_v45_NameFromUserIdAsync_0;
        v50.rank.Text = v46;
        v50.avatar.Image = "https://www.roblox.com/headshot-thumbnail/image?userId=" .. v47.key .. "&width=420&height=420&format=png";
        v50.username.Text = l_v45_NameFromUserIdAsync_0;
        v50.amount.Text = l_value_0;
        v50.Parent = v42;
        --if v46 <= 3 then
        --    if v40:FindFirstChild(l_v45_NameFromUserIdAsync_0) == nil then
        --        local l_NumberValue_0 = Instance.new("NumberValue");
        --        l_NumberValue_0.Name = l_v45_NameFromUserIdAsync_0;
        --        l_NumberValue_0.Value = v46;
        --        l_NumberValue_0.Parent = v40;
        --    elseif v40:FindFirstChild(l_v45_NameFromUserIdAsync_0) then
        --        v40[l_v45_NameFromUserIdAsync_0].Value = v46;
        --    end;
        --elseif v46 > 3 and v40:FindFirstChild(l_v45_NameFromUserIdAsync_0) then
        --    v40[l_v45_NameFromUserIdAsync_0]:Destroy();
        --    print(l_v45_NameFromUserIdAsync_0 .. " is no longer a top donor!");
        --end;
    end;
end;
return v0;