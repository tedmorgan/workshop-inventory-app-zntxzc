-- Remap workshop inventory from the previous phone to the new phone.
--
-- Old device_id: 2ACEEF79-EE10-4ABC-8367-AFAB75323452
-- New device_id: 225F5206-F7B5-4A86-81DE-BC1D546F05FD
--
-- Run this in the Supabase SQL Editor (postgres / service role).
-- The app's anon key cannot update these rows because RLS only allows
-- a device to change its own inventory.
--
-- Photos stay in the tool-images bucket; image_url values do not include
-- device_id, so storage objects do not need to be moved.

-- 1) Preview: how many rows belong to each phone
SELECT
  device_id,
  COUNT(*) AS row_count
FROM public.tool_inventory
WHERE device_id IN (
  '2ACEEF79-EE10-4ABC-8367-AFAB75323452',
  '225F5206-F7B5-4A86-81DE-BC1D546F05FD'
)
GROUP BY device_id
ORDER BY device_id;

-- 2) Move every inventory row from the old phone to the new phone.
--    If the new phone already has rows, those stay; the old rows are added
--    under the same new device_id.
BEGIN;

UPDATE public.tool_inventory
SET device_id = '225F5206-F7B5-4A86-81DE-BC1D546F05FD'
WHERE device_id = '2ACEEF79-EE10-4ABC-8367-AFAB75323452';

COMMIT;

-- 3) Verify: old device_id should be 0; new device_id should hold the inventory
SELECT
  COUNT(*) FILTER (
    WHERE device_id = '2ACEEF79-EE10-4ABC-8367-AFAB75323452'
  ) AS remaining_old_device_rows,
  COUNT(*) FILTER (
    WHERE device_id = '225F5206-F7B5-4A86-81DE-BC1D546F05FD'
  ) AS new_device_rows
FROM public.tool_inventory
WHERE device_id IN (
  '2ACEEF79-EE10-4ABC-8367-AFAB75323452',
  '225F5206-F7B5-4A86-81DE-BC1D546F05FD'
);

-- Undo is not a simple reverse UPDATE: if the new phone already had rows,
-- those would be moved too. Restore from a backup or re-run a targeted
-- UPDATE using the row ids captured before the change.
