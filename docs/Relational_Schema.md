# Nea'ma — Complete Mapped Relational Schema

16-relation normalized implementation schema mapped from the Chen-notation EERD (Elmasri & Navathe 7-step mapping rules). Primary keys are in **bold**; foreign keys are in *italics*.

1. **PARTNER_** (**PARTNER_ID**, PARTNER_NAME, EMAIL, CITY, STREET, POSTAL_CODE)
2. **PARTNER_PHONE** (**PARTNER_ID**, **PHONE_NUMBER**) — *FK: PARTNER_ID → PARTNER_(PARTNER_ID)*
3. **DONOR** (**DONOR_ID**, FOOD_LICENSE_NO, DONOR_TYPE) — *FK: DONOR_ID → PARTNER_(PARTNER_ID)*
4. **RECIPIENT** (**RECIPIENT_ID**, CHARITY_REG_NO, PEOPLE_SERVED, RECIPIENT_TYPE) — *FK: RECIPIENT_ID → PARTNER_(PARTNER_ID)*
5. **FOOD_ITEM** (**FOOD_ITEM_ID**, ITEM_NAME, CATEGORY, STORAGE_TYPE, UNIT)
6. **WAREHOUSE** (**WarehouseID**, WarehouseName, Location, CapacityKg, HasColdStorage, *ManagerID*) — *FK: ManagerID → WAREHOUSE_MANAGER(EmployeeID) [UNIQUE, NOT NULL]*
7. **EMPLOYEE** (**EmployeeID**, Name, JobType, HireDate, Salary, *WarehouseID*, *SupervisorID*) — *FKs: WarehouseID → WAREHOUSE; SupervisorID → EMPLOYEE*
8. **WAREHOUSE_MANAGER** (**EmployeeID**, ApprovalLimitKg) — *FK: EmployeeID → EMPLOYEE(EmployeeID)*
9. **QUALITY_INSPECTOR** (**EmployeeID**, InspectorLicenseNo, LicenseExpiry) — *FK: EmployeeID → EMPLOYEE(EmployeeID)*
10. **VOLUNTEER** (**VolunteerID**, FirstName, LastName, Phone, DateOfBirth, HasDriverLicense, *WarehouseID*) — *FK: WarehouseID → WAREHOUSE(WarehouseID)*
11. **AvailableDay** (**VolunteerID**, **AvailableDay**) — *FK: VolunteerID → VOLUNTEER(VolunteerID)*
12. **Donation** (**DonationID**, Status, DonationDate, *DonorID*) — *FK: DonorID → DONOR(DONOR_ID)*
13. **DonationItem** (**ItemNo**, **DonationID**, Quantity, ExpiryDate, *FoodItemID*) — *FKs: DonationID → Donation; FoodItemID → FOOD_ITEM*
14. **Pickup** (**PickupID**, ScheduledAt, CompletedAt, VehiclePlate, *VolunteerID*, *DonationID*) — *FKs: VolunteerID → VOLUNTEER; DonationID → Donation [UNIQUE]*
15. **INVENTORY_LOT** (**WarehouseID**, **LotNo**, *DonationID*, *ItemNo*, QuantityOnHand, ReceivedDate, StorageZone, *InspectorID*, InspectionDate, Result) — *FKs: WarehouseID → WAREHOUSE; (ItemNo, DonationID) → DonationItem; InspectorID → QUALITY_INSPECTOR*
16. **FOOD_REQUEST** (**RequestID**, *RecipientID*, *FoodItemID*, QuantityNeeded, Priority, Status, RequestDate, NeededBy, *ApprovedBy*) — *FKs: RecipientID → RECIPIENT; FoodItemID → FOOD_ITEM; ApprovedBy → WAREHOUSE_MANAGER*
17. **DISTRIBUTION** (**DistributionID**, *RequestID*, *VolunteerID*, DispatchDate, DeliveredAt, ReceivedBy) — *FKs: RequestID → FOOD_REQUEST; VolunteerID → VOLUNTEER*
18. **INCLUDES** (**DistributionID**, **WarehouseID**, **LotNo**, QuantityShipped) — *FKs: DistributionID → DISTRIBUTION; (WarehouseID, LotNo) → INVENTORY_LOT*
