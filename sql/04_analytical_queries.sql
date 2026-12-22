-- ============================================================================
-- Nea'ma: Food Resource Network Database System
-- 04_analytical_queries.sql — 26 Business & Operational Queries
-- ============================================================================
USE FoodResourceNetwork;
GO

-- 1. Pattern Matching & Sorting (food items containing 'ea')
SELECT STORAGE_TYPE, ITEM_NAME, CATEGORY
FROM FOOD_ITEM
WHERE ITEM_NAME LIKE '%ea%'
ORDER BY CATEGORY, ITEM_NAME;

-- 2. Contact Redundancy Check (phone count per partner)
SELECT PARTNER_ID, COUNT(PHONE_NUMBER) AS PHONE_NUMBER
FROM PARTNER_PHONE
GROUP BY PARTNER_ID;

-- 3. Community Reach & Average Beneficiary Headcount
SELECT SUM(PEOPLE_SERVED) AS TOTAL_PEOPLE_SERVED, AVG(PEOPLE_SERVED) AS AVG_PEOPLE_SERVED
FROM RECIPIENT;

-- 4. Overlapping Partner Subclasses (Donor & Recipient)
SELECT PARTNER_.PARTNER_ID, PARTNER_NAME, CITY, DONOR_TYPE, RECIPIENT_TYPE
FROM PARTNER_
JOIN DONOR ON PARTNER_.PARTNER_ID = DONOR.DONOR_ID
JOIN RECIPIENT ON DONOR.DONOR_ID = RECIPIENT.RECIPIENT_ID;

-- 5. 90-Day Inspector License Expiry Alerts
DECLARE @DemoDate DATE = '2026-12-09';
SELECT qi.EmployeeID, e.Name, qi.InspectorLicenseNo, qi.LicenseExpiry
FROM dbo.QUALITY_INSPECTOR AS qi
INNER JOIN dbo.EMPLOYEE AS e ON e.EmployeeID = qi.EmployeeID
WHERE qi.LicenseExpiry >= @DemoDate AND qi.LicenseExpiry <= DATEADD(DAY, 90, @DemoDate)
ORDER BY qi.LicenseExpiry ASC;

-- 6. Staffing Costs at Hubs with >= 3 Employees
SELECT w.WarehouseID, w.WarehouseName,
       COUNT(e.EmployeeID) AS EmployeeCount,
       CAST(AVG(e.Salary) AS DECIMAL(10, 2)) AS AverageSalary,
       MAX(e.Salary) AS MaximumSalary
FROM dbo.WAREHOUSE AS w
INNER JOIN dbo.EMPLOYEE AS e ON e.WarehouseID = w.WarehouseID
GROUP BY w.WarehouseID, w.WarehouseName
HAVING COUNT(e.EmployeeID) >= 3
ORDER BY w.WarehouseID;

-- 7. Manager Approval Workload
SELECT e.EmployeeID AS ManagerID, e.Name AS ManagerName, w.WarehouseName,
       wm.ApprovalLimitKg,
       COUNT(fr.RequestID) AS ApprovedRequestCount,
       SUM(fr.QuantityNeeded) AS TotalApprovedKg,
       MAX(fr.QuantityNeeded) AS LargestApprovedRequestKg
FROM dbo.WAREHOUSE_MANAGER AS wm
INNER JOIN dbo.EMPLOYEE AS e ON e.EmployeeID = wm.EmployeeID
INNER JOIN dbo.WAREHOUSE AS w ON w.ManagerID = wm.EmployeeID
INNER JOIN dbo.FOOD_REQUEST AS fr ON fr.ApprovedBy = wm.EmployeeID
GROUP BY e.EmployeeID, e.Name, w.WarehouseName, wm.ApprovalLimitKg
ORDER BY e.EmployeeID;

-- 8. Recursive Supervision Hierarchy Self-Join
SELECT staff.EmployeeID AS EmployeeID, staff.Name AS Name, staff.JobType AS EmployeeJobType,
       staffwarehouse.WarehouseName AS EmployeeWarehouse,
       supervisor.EmployeeID AS SupervisorID, supervisor.Name AS SupervisorName,
       supervisor.JobType AS SupervisorJobType, supervisorwarehouse.WarehouseName AS SupervisorWarehouse,
       CASE WHEN staff.WarehouseID <> supervisor.WarehouseID THEN N'Different warehouses' ELSE N'Same warehouse' END AS SupervisionWarehouseFlag
FROM dbo.EMPLOYEE AS staff
INNER JOIN dbo.EMPLOYEE AS supervisor ON staff.SupervisorID = supervisor.EmployeeID
INNER JOIN dbo.WAREHOUSE AS staffwarehouse ON staff.WarehouseID = staffwarehouse.WarehouseID
INNER JOIN dbo.WAREHOUSE AS supervisorwarehouse ON supervisor.WarehouseID = supervisorwarehouse.WarehouseID
ORDER BY supervisor.EmployeeID, staff.EmployeeID;

-- 9. Above-Average Warehouse Salaries (Correlated Subquery)
SELECT e.EmployeeID, e.Name, e.WarehouseID, e.Salary,
       (SELECT AVG(e2.Salary) FROM dbo.EMPLOYEE AS e2 WHERE e2.WarehouseID = e.WarehouseID) AS WarehouseAverageSalary
FROM dbo.EMPLOYEE AS e
WHERE e.Salary > (SELECT AVG(e3.Salary) FROM dbo.EMPLOYEE AS e3 WHERE e3.WarehouseID = e.WarehouseID)
ORDER BY e.WarehouseID, e.Salary DESC;

-- 10. Derived Volunteer Age
SELECT FirstName, LastName, DateOfBirth, DATEDIFF(YEAR, DateOfBirth, GETDATE()) AS Age
FROM VOLUNTEER;

-- 11. Volunteer Hub Assignment
SELECT v.VolunteerID, v.FirstName, v.LastName, w.WarehouseID, w.WarehouseName, w.Location
FROM dbo.VOLUNTEER AS v
INNER JOIN dbo.WAREHOUSE AS w ON v.WarehouseID = w.WarehouseID;

-- 12. Near-Expiry Items (Upcoming 7 Days)
SELECT ItemNo, DonationID, ExpiryDate
FROM DonationItem
WHERE ExpiryDate BETWEEN CAST(GETDATE() AS DATE) AND DATEADD(DAY, 7, CAST(GETDATE() AS DATE));

-- 13. Derived Donation TotalQuantity
SELECT DonationID, COUNT(ItemNo) AS Total_Item, SUM(Quantity) AS Total_Quantity
FROM DonationItem
GROUP BY DonationID;

-- 14. Volunteer Pickup Workload (LEFT JOIN)
SELECT v.VolunteerID, v.FirstName, v.LastName, COUNT(PickupID) AS PickupCount
FROM VOLUNTEER v
LEFT JOIN Pickup p ON p.VolunteerID = v.VolunteerID
GROUP BY v.VolunteerID, v.FirstName, v.LastName
ORDER BY PickupCount DESC;

-- 15. Unassigned Friday Volunteer Drivers (Nested IN / NOT IN)
SELECT VolunteerID, FirstName, LastName
FROM VOLUNTEER
WHERE HasDriverLicense = 1
  AND VolunteerID IN (SELECT VolunteerID FROM AvailableDay WHERE AvailableDay = 'Friday')
  AND VolunteerID NOT IN (SELECT VolunteerID FROM Pickup);

-- 16. Pending Quality Inspections
SELECT WarehouseID, LotNo, DonationID, ItemNo, QuantityOnHand, StorageZone, ReceivedDate
FROM INVENTORY_LOT
WHERE InspectorID IS NULL AND QuantityOnHand > 0
ORDER BY ReceivedDate;

-- 17. Warehouses with >= 20 kg Passed Stock
SELECT w.WarehouseID, w.WarehouseName, COUNT(*) AS [Passed Lots], SUM(l.QuantityOnHand) AS [Passed Stock (kg)]
FROM INVENTORY_LOT l
JOIN WAREHOUSE w ON l.WarehouseID = w.WarehouseID
WHERE l.Result = 'Pass'
GROUP BY w.WarehouseID, w.WarehouseName
HAVING SUM(l.QuantityOnHand) >= 20;

-- 18. Donation Lot Retention Percentage
SELECT di.DonationID, di.ItemNo, COUNT(*) AS [Lots Created], SUM(l.QuantityOnHand) AS [On Hand (kg)],
       di.Quantity AS [Donated (kg)], SUM(l.QuantityOnHand) * 100 / di.Quantity AS [Percent Still On Hand]
FROM DonationItem di
JOIN INVENTORY_LOT l ON di.DonationID = l.DonationID AND di.ItemNo = l.ItemNo
GROUP BY di.DonationID, di.ItemNo, di.Quantity
ORDER BY di.DonationID, di.ItemNo;

-- 19. Inspector Activity Audit (RIGHT OUTER JOIN)
SELECT e.EmployeeID, e.Name AS Inspector, qi.LicenseExpiry,
       l.WarehouseID, l.LotNo, l.InspectionDate, l.Result
FROM INVENTORY_LOT l
RIGHT OUTER JOIN QUALITY_INSPECTOR qi ON l.InspectorID = qi.EmployeeID
JOIN EMPLOYEE e ON qi.EmployeeID = e.EmployeeID
ORDER BY e.EmployeeID;

-- 20. FEFO Untouched Releasable Lots (NOT EXISTS)
SELECT l.WarehouseID, l.LotNo, l.DonationID, l.ItemNo, l.QuantityOnHand, di.ExpiryDate,
       DATEDIFF(DAY, '2026-12-09', di.ExpiryDate) AS [Days Left]
FROM INVENTORY_LOT l
JOIN DonationItem di ON l.DonationID = di.DonationID AND l.ItemNo = di.ItemNo
WHERE l.Result = 'Pass' AND l.QuantityOnHand > 0 AND di.ExpiryDate > '2026-12-09'
  AND NOT EXISTS (SELECT * FROM INCLUDES inc WHERE inc.WarehouseID = l.WarehouseID AND inc.LotNo = l.LotNo)
ORDER BY di.ExpiryDate;

-- 21. Open Urgent Food Requests
SELECT RequestID, RecipientID, FoodItemID, QuantityNeeded, Status, NeededBy
FROM FOOD_REQUEST
WHERE Priority = 'Urgent' AND Status IN ('Pending', 'Approved', 'Partially Fulfilled')
ORDER BY NeededBy;

-- 22. Outstanding Request Balances
SELECT FOOD_REQUEST.RequestID,
       COUNT(DISTINCT DISTRIBUTION.DistributionID) AS [Distributions Made],
       SUM(INCLUDES.QuantityShipped) AS [Total Shipped],
       FOOD_REQUEST.QuantityNeeded,
       FOOD_REQUEST.QuantityNeeded - SUM(INCLUDES.QuantityShipped) AS Outstanding
FROM FOOD_REQUEST
JOIN DISTRIBUTION ON FOOD_REQUEST.RequestID = DISTRIBUTION.RequestID
JOIN INCLUDES ON DISTRIBUTION.DistributionID = INCLUDES.DistributionID
GROUP BY FOOD_REQUEST.RequestID, FOOD_REQUEST.QuantityNeeded
HAVING SUM(INCLUDES.QuantityShipped) < FOOD_REQUEST.QuantityNeeded;

-- 23. Aggregate Analysis by Priority Level
SELECT Priority, COUNT(*) AS Requests, COUNT(ApprovedBy) AS [Approved Requests],
       SUM(QuantityNeeded) AS [Total Quantity Needed],
       AVG(DATEDIFF(DAY, RequestDate, NeededBy) * 1.0) AS [Average Lead Time (Days)]
FROM FOOD_REQUEST
GROUP BY Priority
HAVING COUNT(*) >= 2;

-- 24. Demand vs. Releasable Stock Reconciliation (FULL OUTER JOIN on Views)
SELECT d.FoodItemID AS [Demand Item], d.ItemName AS [Demand Item Name], d.OpenDemand AS [Open Demand],
       s.FoodItemID AS [Stock Item], s.ItemName AS [Stock Item Name], s.Releasable AS [Releasable Stock]
FROM Open_Demand d
FULL OUTER JOIN Releasable_Stock s ON d.FoodItemID = s.FoodItemID;

-- 25. Multi-Warehouse Shipments
SELECT DISTRIBUTION.DistributionID, FOOD_REQUEST.RequestID, PARTNER_.PARTNER_NAME AS Recipient,
       VOLUNTEER.FirstName + ' ' + VOLUNTEER.LastName AS Volunteer
FROM DISTRIBUTION
JOIN FOOD_REQUEST ON DISTRIBUTION.RequestID = FOOD_REQUEST.RequestID
JOIN PARTNER_ ON FOOD_REQUEST.RecipientID = PARTNER_.PARTNER_ID
JOIN VOLUNTEER ON DISTRIBUTION.VolunteerID = VOLUNTEER.VolunteerID
WHERE DISTRIBUTION.DistributionID IN (
    SELECT DistributionID FROM INCLUDES GROUP BY DistributionID HAVING COUNT(DISTINCT WarehouseID) >= 2
);
