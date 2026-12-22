-- ============================================================================
-- Nea'ma: Food Resource Network Database System
-- 02_triggers_and_views.sql — Triggers & Analytical Views
-- ============================================================================

-- Trigger 1: Default phone record upon new Partner insert
CREATE TRIGGER trig
ON PARTNER_
FOR INSERT
AS
BEGIN
    DECLARE @ID INT;
    SELECT @ID = I.PARTNER_ID FROM INSERTED I;
    INSERT INTO PARTNER_PHONE VALUES (@ID, 0000);
    PRINT 'TRIGGER SUCCESSFULLY EXECUTED';
END;
GO

-- Trigger 2: Warehouse manager must work at the warehouse they manage (1:1)
CREATE OR ALTER TRIGGER dbo.trg_manages_works_at
ON dbo.WAREHOUSE
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(ManagerID)
    BEGIN
        IF EXISTS (
            SELECT 1
            FROM inserted AS i
            LEFT JOIN dbo.EMPLOYEE AS e ON e.EmployeeID = i.ManagerID
            LEFT JOIN dbo.WAREHOUSE_MANAGER AS wm ON wm.EmployeeID = i.ManagerID
            WHERE i.ManagerID IS NOT NULL
              AND (e.EmployeeID IS NULL OR wm.EmployeeID IS NULL OR e.WarehouseID <> i.WarehouseID)
        )
        BEGIN
            RAISERROR('Warehouse manager must be assigned to the same warehouse they manage.', 16, 1);
            ROLLBACK TRANSACTION;
        END
    END
END;
GO

-- Trigger 3: Log expiry dates into DonationItemAudit on item insert
CREATE TRIGGER trg_donationitem_expiry
ON DonationItem
FOR INSERT
AS
BEGIN
    DECLARE @DonationID INT, @ItemNo INT, @ExpiryDate DATE;
    SELECT @DonationID = i.DonationID, @ItemNo = i.ItemNo, @ExpiryDate = i.ExpiryDate FROM inserted i;
    INSERT INTO DonationItemAudit VALUES (@ItemNo, @DonationID, @ExpiryDate);
    PRINT 'Trigger successfully executed';
END;
GO

-- Trigger 4: Cold-chain compliance (block chilled/frozen items without cold storage)
CREATE TRIGGER trg_lot_cold_chain
ON INVENTORY_LOT
FOR INSERT
AS
BEGIN
    DECLARE @wid INT, @lot INT, @storage VARCHAR(10), @cold INT;
    SELECT @wid = i.WarehouseID, @lot = i.LotNo FROM inserted i;
    SELECT @storage = f.STORAGE_TYPE
    FROM inserted i, DonationItem di, FOOD_ITEM f
    WHERE i.DonationID = di.DonationID AND i.ItemNo = di.ItemNo AND di.FoodItemID = f.FOOD_ITEM_ID;
    SELECT @cold = w.HasColdStorage
    FROM inserted i, WAREHOUSE w
    WHERE i.WarehouseID = w.WarehouseID;

    DELETE FROM INVENTORY_LOT
    WHERE WarehouseID = @wid AND LotNo = @lot
      AND @storage IN ('Chilled', 'Frozen') AND @cold = 0;
    PRINT 'Cold chain trigger executed';
END;
GO

-- Trigger 5: Automatically deduct shipped quantity from warehouse lot inventory
CREATE TRIGGER trg_includes_deduct
ON INCLUDES
FOR INSERT
AS
BEGIN
    DECLARE @wid INT, @lot INT, @qty DECIMAL(10, 2);
    SELECT @wid = i.WarehouseID, @lot = i.LotNo, @qty = i.QuantityShipped FROM inserted i;
    UPDATE INVENTORY_LOT
    SET QuantityOnHand = QuantityOnHand - @qty
    WHERE WarehouseID = @wid AND LotNo = @lot;
    PRINT 'Trigger successfully executed';
END;
GO

-- View 1: Open Charity Demand
CREATE VIEW Open_Demand (FoodItemID, ItemName, OpenDemand) AS
SELECT FOOD_ITEM.FOOD_ITEM_ID, FOOD_ITEM.ITEM_NAME, SUM(FOOD_REQUEST.QuantityNeeded)
FROM FOOD_REQUEST
JOIN FOOD_ITEM ON FOOD_REQUEST.FoodItemID = FOOD_ITEM.FOOD_ITEM_ID
WHERE FOOD_REQUEST.Status IN ('Pending', 'Approved', 'Partially Fulfilled')
GROUP BY FOOD_ITEM.FOOD_ITEM_ID, FOOD_ITEM.ITEM_NAME;
GO

-- View 2: Releasable Quality-Passed Stock
CREATE VIEW Releasable_Stock (FoodItemID, ItemName, Releasable) AS
SELECT FOOD_ITEM.FOOD_ITEM_ID, FOOD_ITEM.ITEM_NAME, SUM(INVENTORY_LOT.QuantityOnHand)
FROM INVENTORY_LOT
JOIN DonationItem ON INVENTORY_LOT.DonationID = DonationItem.DonationID AND INVENTORY_LOT.ItemNo = DonationItem.ItemNo
JOIN FOOD_ITEM ON DonationItem.FoodItemID = FOOD_ITEM.FOOD_ITEM_ID
WHERE INVENTORY_LOT.Result = 'Pass' AND INVENTORY_LOT.QuantityOnHand > 0
GROUP BY FOOD_ITEM.FOOD_ITEM_ID, FOOD_ITEM.ITEM_NAME;
GO
