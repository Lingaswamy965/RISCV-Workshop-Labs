# Expected Results

Student ID 2550401; selected ID 50401.

Independent arithmetic:

- A=50; B=4; C=1; D=10.
- Sum=50+4=54 (0x36).
- Y=54×1=54 (0x36).
- Error must be zero for a correct valid output.
- During reset, input validity is zero.
- Thereafter, input validity is intended to alternate between 1 and 0.
- valid_s1 is delayed one clock from valid_in, and valid_out is delayed two clocks from valid_in.

The source asserts passed on the first valid matching result and failed on a valid mismatch. See the [theoretical timing table](../Documentation/Cycle_by_Cycle_Analysis.md).
