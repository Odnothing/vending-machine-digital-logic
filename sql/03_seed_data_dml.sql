-- ============================================================================
-- Nea'ma: Food Resource Network Database System
-- 03_seed_data_dml.sql — Sample Data (5–7 Records per Table)
-- ============================================================================
USE FoodResourceNetwork;
GO

INSERT INTO PARTNER_ VALUES (1001, 'Good_will', 'Good_will2@gmail.com', 'Zamalek', 'Mounir st', 10005);
INSERT INTO PARTNER_ VALUES (1002, 'Orpha_Care', 'orpha_Care34@outlook.com', 'Shrouk', 'Azizia st', 10245);
INSERT INTO PARTNER_ VALUES (1003, 'Jerry&Co', 'JERRYCO1@gmail.com', 'Zamalek', 'Laker st', 10001);
INSERT INTO PARTNER_ VALUES (1004, 'Douha', 'Douha20@gmail.com', 'Rehab', 'Ibrahim Shoukry st', 10483);
INSERT INTO PARTNER_ VALUES (1005, 'Nestle', 'Nestle@hotmail.com', 'Maadi', 'Nasr std', 10184);
INSERT INTO PARTNER_ VALUES (1006, 'Baraka', 'Baraka01@outlook.com', 'Nasr city', 'Makram Ebeid st', 10574);

INSERT INTO FOOD_ITEM VALUES (2001, 'beef', 'MEAT', 'FROZEN', 1);
INSERT INTO FOOD_ITEM VALUES (2002, 'lamb', 'MEAT', 'FROZEN', 1);
INSERT INTO FOOD_ITEM VALUES (2003, 'rice', 'GRAINS', 'AMBIENT', 2);
INSERT INTO FOOD_ITEM VALUES (2004, 'chicken', 'MEAT', 'FROZEN', 1);
INSERT INTO FOOD_ITEM VALUES (2005, 'beans', 'GRAINS', 'AMBIENT', 2);
INSERT INTO FOOD_ITEM VALUES (2006, 'bread', 'GRAINS', 'AMBIENT', 2);

INSERT INTO PARTNER_PHONE VALUES (1001, 0101234567);
INSERT INTO PARTNER_PHONE VALUES (1001, 0101234568);
INSERT INTO PARTNER_PHONE VALUES (1002, 0101771231);
INSERT INTO PARTNER_PHONE VALUES (1003, 0101260235);
INSERT INTO PARTNER_PHONE VALUES (1004, 0108235231);
INSERT INTO PARTNER_PHONE VALUES (1005, 0101231231);
INSERT INTO PARTNER_PHONE VALUES (1006, 0101485231);

INSERT INTO RECIPIENT VALUES (1001, 01, 364, 'RETAIL');
INSERT INTO RECIPIENT VALUES (1002, 02, 686, 'CHARITY');
INSERT INTO RECIPIENT VALUES (1003, 03, 485, 'MANUFACTURER');
INSERT INTO RECIPIENT VALUES (1004, 04, 57, 'FOOD SERVICE');
INSERT INTO RECIPIENT VALUES (1005, 05, 96, 'FOOD SERVICE');

INSERT INTO DONOR VALUES (1001, 01, 'RETAIL');
INSERT INTO DONOR VALUES (1003, 02, 'MANUFACTURER');
INSERT INTO DONOR VALUES (1004, 03, 'FOOD SERVICE');
INSERT INTO DONOR VALUES (1005, 04, 'FOOD SERVICE');
INSERT INTO DONOR VALUES (1006, 05, 'CHARITY');
GO

INSERT INTO dbo.WAREHOUSE (WarehouseID, WarehouseName, Location, CapacityKg, HasColdStorage, ManagerID)
VALUES
(6001, N'Cairo Central Warehouse', N'Nasr City, Cairo', 1200.00, 1, NULL),
(6002, N'Giza Distribution Hub', N'6th of October, Giza', 1000.00, 1, NULL),
(6003, N'Alexandria Warehouse', N'Smouha, Alexandria', 900.00, 0, NULL),
(6004, N'Tanta Storage Centre', N'Tanta, Gharbia', 750.00, 0, NULL),
(6005, N'Fayoum Regional Warehouse', N'Fayoum City, Fayoum', 650.00, 0, NULL);
GO

INSERT INTO dbo.EMPLOYEE (EmployeeID, Name, JobType, HireDate, Salary, WarehouseID, SupervisorID)
VALUES
(7001, N'Ahmed Hassan', N'Manager', '2022-01-10', 18000.00, 6001, NULL),
(7002, N'Mona Adel', N'Manager', '2022-03-15', 17500.00, 6002, NULL),
(7003, N'Omar Samir', N'Manager', '2021-11-01', 19000.00, 6003, NULL),
(7004, N'Sara Mahmoud', N'Manager', '2023-02-20', 17000.00, 6004, NULL),
(7005, N'Karim Nabil', N'Manager', '2022-08-05', 16800.00, 6005, NULL),
(7006, N'Yara Mostafa', N'Inspector', '2023-04-12', 11000.00, 6001, 7001),
(7007, N'Noha Ibrahim', N'Inspector', '2023-06-18', 10800.00, 6002, 7002),
(7008, N'Khaled Tamer', N'Inspector', '2022-09-25', 11200.00, 6003, 7003),
(7009, N'Dina Ashraf', N'Inspector', '2024-01-08', 10500.00, 6004, 7004),
(7010, N'Youssef Hany', N'Inspector', '2023-10-11', 10700.00, 6005, 7005),
(7011, N'Mariam Fathy', N'Staff', '2024-05-02', 7500.00, 6001, 7006),
(7012, N'Peter Nader', N'Staff', '2024-07-14', 8200.00, 6002, 7006);
GO

INSERT INTO dbo.WAREHOUSE_MANAGER (EmployeeID, ApprovalLimitKg)
VALUES (7001, 500.00), (7002, 450.00), (7003, 600.00), (7004, 400.00), (7005, 350.00);
GO

INSERT INTO dbo.QUALITY_INSPECTOR (EmployeeID, InspectorLicenseNo, LicenseExpiry)
VALUES
(7006, N'QIN-2026-001', '2027-01-15'),
(7007, N'QIN-2027-002', '2027-06-30'),
(7008, N'QIN-2027-003', '2027-08-31'),
(7009, N'QIN-2028-004', '2028-02-29'),
(7010, N'QIN-2028-005', '2028-05-31');
GO

UPDATE dbo.WAREHOUSE SET ManagerID = 7001 WHERE WarehouseID = 6001;
UPDATE dbo.WAREHOUSE SET ManagerID = 7002 WHERE WarehouseID = 6002;
UPDATE dbo.WAREHOUSE SET ManagerID = 7003 WHERE WarehouseID = 6003;
UPDATE dbo.WAREHOUSE SET ManagerID = 7004 WHERE WarehouseID = 6004;
UPDATE dbo.WAREHOUSE SET ManagerID = 7005 WHERE WarehouseID = 6005;
GO
ALTER TABLE dbo.WAREHOUSE ALTER COLUMN ManagerID INT NOT NULL;
GO

INSERT INTO dbo.VOLUNTEER (VolunteerID, FirstName, LastName, Phone, DateOfBirth, HasDriverLicense, WarehouseID)
VALUES
(3001, 'Ahmed', 'Hassan', '01001234567', '1998-03-12', 1, 6001),
(3002, 'Mariam', 'Adel', '01112345678', '2000-07-25', 1, 6001),
(3003, 'Omar', 'Khaled', '01223456789', '1997-11-02', 1, 6002),
(3004, 'Nour', 'Samir', '01534567890', '2001-01-18', 1, 6003),
(3005, 'Youssef', 'Tamer', '01045678901', '1999-09-30', 1, 6004),
(3006, 'Salma', 'Ibrahim', '01156789012', '2002-05-09', 0, 6005);
GO

INSERT INTO AvailableDay (VolunteerID, AvailableDay)
VALUES (3001, 'Saturday'), (3001, 'Monday'), (3002, 'Sunday'), (3003, 'Tuesday'), (3004, 'Wednesday'), (3005, 'Friday'), (3006, 'Thursday');

INSERT INTO Donation (DonationID, DonorID, [Status], DonationDate)
VALUES
(4001, 1001, 'Collected', '2026-11-02'),
(4002, 1006, 'Collected', '2026-11-05'),
(4003, 1003, 'Collected', '2026-11-09'),
(4004, 1005, 'Collected', '2026-11-12'),
(4005, 1001, 'Collected', '2026-11-16'),
(4006, 1004, 'Pending', '2026-11-20');

INSERT INTO DonationItem (DonationID, ItemNo, FoodItemID, Quantity, ExpiryDate)
VALUES
(4001, 1, 2001, 40, '2026-12-03'),
(4001, 2, 2002, 25, '2027-01-15'),
(4002, 1, 2003, 80, '2027-03-01'),
(4003, 1, 2004, 30, '2026-12-06'),
(4004, 1, 2005, 50, '2027-02-10'),
(4005, 1, 2001, 35, '2027-01-05'),
(4006, 1, 2006, 20, '2027-02-28');

INSERT INTO Pickup (PickupID, ScheduledAt, CompletedAt, VehiclePlate, VolunteerID, DonationID)
VALUES
(5001, '2026-11-03 09:00', '2026-11-03 11:30', 'ABC 1234', 3001, 4001),
(5002, '2026-11-06 10:00', '2026-11-06 12:15', 'XYZ 5678', 3002, 4002),
(5003, '2026-11-10 08:30', '2026-11-10 10:45', 'DEF 4321', 3003, 4003),
(5004, '2026-11-13 13:00', '2026-11-13 15:20', 'GHI 8765', 3004, 4004),
(5005, '2026-11-17 09:30', '2026-11-17 11:50', 'JKL 2468', 3001, 4005);
GO

INSERT INTO INVENTORY_LOT (WarehouseID, LotNo, DonationID, ItemNo, QuantityOnHand, ReceivedDate, StorageZone, InspectorID, InspectionDate, Result)
VALUES (6001, 1, 4001, 1, 40, '2026-11-04', 'Frozen', 7006, '2026-11-05', 'Pass');
INSERT INTO INVENTORY_LOT (WarehouseID, LotNo, DonationID, ItemNo, QuantityOnHand, ReceivedDate, StorageZone, InspectorID, InspectionDate, Result)
VALUES (6001, 2, 4001, 2, 15, '2026-11-04', 'Frozen', 7007, '2026-11-05', 'Pass');
INSERT INTO INVENTORY_LOT (WarehouseID, LotNo, DonationID, ItemNo, QuantityOnHand, ReceivedDate, StorageZone, InspectorID, InspectionDate, Result)
VALUES (6001, 3, 4005, 1, 35, '2026-11-18', 'Frozen', 7009, '2026-11-19', 'Fail');
INSERT INTO INVENTORY_LOT (WarehouseID, LotNo, DonationID, ItemNo, QuantityOnHand, ReceivedDate, StorageZone, InspectorID, InspectionDate, Result)
VALUES (6002, 1, 4001, 2, 10, '2026-11-04', 'Frozen', 7007, '2026-11-05', 'Pass');
INSERT INTO INVENTORY_LOT (WarehouseID, LotNo, DonationID, ItemNo, QuantityOnHand, ReceivedDate, StorageZone)
VALUES (6002, 2, 4003, 1, 30, '2026-11-11', 'Frozen');
INSERT INTO INVENTORY_LOT (WarehouseID, LotNo, DonationID, ItemNo, QuantityOnHand, ReceivedDate, StorageZone, InspectorID, InspectionDate, Result)
VALUES (6003, 1, 4002, 1, 80, '2026-11-07', 'Ambient', 7008, '2026-11-08', 'Pass');
INSERT INTO INVENTORY_LOT (WarehouseID, LotNo, DonationID, ItemNo, QuantityOnHand, ReceivedDate, StorageZone)
VALUES (6004, 1, 4004, 1, 50, '2026-11-14', 'Ambient');
GO

INSERT INTO FOOD_REQUEST (RequestID, RecipientID, FoodItemID, QuantityNeeded, Priority, Status, RequestDate, NeededBy, ApprovedBy)
VALUES
(8001, 1001, 2001, 30.00, 'Urgent', 'Fulfilled', '2026-12-01', '2026-12-06', 7001),
(8002, 1002, 2002, 40.00, 'Normal', 'Fulfilled', '2026-12-02', '2026-12-10', 7002),
(8003, 1003, 2002, 100.00, 'Urgent', 'Partially Fulfilled', '2026-12-02', '2026-12-15', 7001),
(8004, 1004, 2002, 10.00, 'Low', 'Fulfilled', '2026-12-03', '2026-12-12', 7002),
(8005, 1001, 2004, 15.00, 'Urgent', 'Pending', '2026-12-07', '2026-12-20', NULL),
(8006, 1002, 2005, 10.00, 'Normal', 'Rejected', '2026-12-05', '2026-12-18', NULL);

INSERT INTO DISTRIBUTION (DistributionID, RequestID, VolunteerID, DispatchDate, DeliveredAt, ReceivedBy)
VALUES
(9001, 8001, 3001, '2026-12-02', '2026-12-03', 'Ahmed Hassan'),
(9002, 8002, 3002, '2026-12-04', '2026-12-05', 'Mona Samir'),
(9003, 8003, 3003, '2026-12-06', '2026-12-07', 'Mohamed Ali'),
(9004, 8003, 3004, '2026-12-08', NULL, NULL),
(9005, 8004, 3001, '2026-12-05', '2026-12-06', 'Sara Adel');

INSERT INTO INCLUDES (DistributionID, WarehouseID, LotNo, QuantityShipped)
VALUES
(9001, 6001, 1, 30.00),
(9002, 6003, 1, 20.00),
(9002, 6004, 1, 20.00),
(9003, 6003, 1, 15.00),
(9004, 6004, 1, 10.00),
(9005, 6003, 1, 5.00),
(9005, 6004, 1, 5.00);
GO
