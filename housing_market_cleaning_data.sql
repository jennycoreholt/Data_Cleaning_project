/* 
DATA CLEANING SQL PROJECT
------------------------------------------------------------------------*/

SELECT *
FROM data_cleaning_project.nashvillehousingdatafordatacleaning;



/*
remove safe updates option REMEMBER TO REVERT THIS BACK TO 1 WHEN FINISHED
------------------------------------------------------------------------*/
SET SQL_SAFE_UPDATES = 0;


-- permanently update sale date
UPDATE data_cleaning_project.nashvillehousingdatafordatacleaning
SET SaleDate = STR_TO_DATE(SaleDate, '%Y-%m-%d');


-- view the update
SELECT *
FROM data_cleaning_project.nashvillehousingdatafordatacleaning;



/*
Separate Property Street Address and City Address
------------------------------------------------------------------------*/
SELECT 
	PropertyAddress
FROM data_cleaning_project.nashvillehousingdatafordatacleaning;

SELECT 
    SUBSTRING(PropertyAddress, 1, LOCATE(',', PropertyAddress) - 1) AS PropertyStreetAddress,
    TRIM(SUBSTRING(PropertyAddress, LOCATE(',', PropertyAddress) + 1)) AS PropertyCity
FROM data_cleaning_project.nashvillehousingdatafordatacleaning;

-- Update table with the new columns
ALTER TABLE nashvillehousingdatafordatacleaning
	ADD PropertyStreetAddress Nvarchar(255);
    
UPDATE nashvillehousingdatafordatacleaning
	SET PropertyStreetAddress = SUBSTRING(PropertyAddress, 1, LOCATE(',', PropertyAddress) - 1);

ALTER TABLE nashvillehousingdatafordatacleaning
	ADD PropertyCity Nvarchar(255);

UPDATE nashvillehousingdatafordatacleaning
	SET PropertyCity = TRIM(SUBSTRING(PropertyAddress, LOCATE(',', PropertyAddress) + 1));

-- Check results
SELECT 
	*
FROM data_cleaning_project.nashvillehousingdatafordatacleaning;



/*
Separate Owners address [testing out substring as a regular expression]
------------------------------------------------------------------------*/
-- [^,]+ extracts all characters until the specified delimiter
SELECT
	TRIM(REGEXP_SUBSTR(OwnerAddress, '[^,]+', 1, 1)) AS OwnersPropertyAddress,
	TRIM(REGEXP_SUBSTR(OwnerAddress, '[^,]+', 1, 2)) AS OwnersCity,
	TRIM(REGEXP_SUBSTR(OwnerAddress, '[^,]+', 1, 3)) AS OwnersState
FROM data_cleaning_project.nashvillehousingdatafordatacleaning;

-- Update the table with the new columns
-- OwnersPropertyAddress
AlTER TABLE nashvillehousingdatafordatacleaning
	ADD OwnersPropertyAddress Nvarchar(255);

UPDATE nashvillehousingdatafordatacleaning
	SET OwnersPropertyAddress = TRIM(REGEXP_SUBSTR(OwnerAddress, '[^,]+', 1, 1));

-- OwnersCity
AlTER TABLE nashvillehousingdatafordatacleaning
	ADD OwnersCity Nvarchar(255);

UPDATE nashvillehousingdatafordatacleaning
	SET OwnersCity = TRIM(REGEXP_SUBSTR(OwnerAddress, '[^,]+', 1, 2));
  
-- OwnersState
AlTER TABLE nashvillehousingdatafordatacleaning
	ADD OwnersState Nvarchar(255);

UPDATE nashvillehousingdatafordatacleaning
	SET OwnersState = TRIM(REGEXP_SUBSTR(OwnerAddress, '[^,]+', 1, 3));

SELECT 
	*
FROM data_cleaning_project.nashvillehousingdatafordatacleaning;



/*
Update SoldAsVacant: column has inconcistent values
------------------------------------------------------------------------*/
SELECT DISTINCT 
	SoldAsVacant,
    COUNT(SoldAsVacant)
FROM data_cleaning_project.nashvillehousingdatafordatacleaning
GROUP BY SoldAsVacant
ORDER BY SoldAsVacant;

-- check code for replacing inconsistent values
SELECT
	SoldAsVacant,
	 CASE
		WHEN SoldAsVacant = "Y" THEN "Yes"
		WHEN SoldAsVacant = "N" THEN "No"
		ELSE SoldAsVacant
		END
FROM data_cleaning_project.nashvillehousingdatafordatacleaning;

-- update table with new values
UPDATE nashvillehousingdatafordatacleaning
SET SoldAsVacant = CASE
	WHEN SoldAsVacant = "Y" THEN "Yes"
	WHEN SoldAsVacant = "N" THEN "No"
	ELSE SoldAsVacant
	END;

-- check results
SELECT DISTINCT 
	SoldAsVacant,
    COUNT(SoldAsVacant)
FROM data_cleaning_project.nashvillehousingdatafordatacleaning
GROUP BY SoldAsVacant
ORDER BY SoldAsVacant;



/*
Remove Duplicates in the data
------------------------------------------------------------------------*/
-- drop the new table when running testing the code multiple times.
DROP TEMPORARY TABLE IF EXISTS dupes;

-- create temporary table for windows function
CREATE TEMPORARY TABLE dupes AS
SELECT 
    *
FROM (
    SELECT 
		*,
        ROW_NUMBER() OVER (
            PARTITION BY ParcelID,
                         PropertyAddress,
                         SalePrice,
                         SaleDate,
                         LegalReference
            ORDER BY UniqueID
        ) AS row_num
    FROM data_cleaning_project.nashvillehousingdatafordatacleaning
) sub
WHERE row_num > 1;

-- Check before deleting
SELECT * FROM dupes;

-- Then delete safely
DELETE FROM data_cleaning_project.nashvillehousingdatafordatacleaning
WHERE UniqueID IN (SELECT UniqueID FROM dupes);

-- check results
SELECT *
FROM data_cleaning_project.nashvillehousingdatafordatacleaning;



/*
Delete unused columns ** never do this with raw data **
------------------------------------------------------------------------*/
ALTER TABLE data_cleaning_project.nashvillehousingdatafordatacleaning
	DROP COLUMN OwnerAddress, 
    DROP COLUMN PropertyAddress,
    DROP COLUMN TaxDistrict;

-- check results
SELECT *
FROM data_cleaning_project.nashvillehousingdatafordatacleaning;

-- re-active safe updates option
SET SQL_SAFE_UPDATES = 1;