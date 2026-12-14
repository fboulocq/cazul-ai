import unittest
from decimal import Decimal

from withdrawals import can_withdraw


class CanWithdrawTest(unittest.TestCase):
    def test_amount_below_the_balance_is_allowed(self):
        self.assertTrue(can_withdraw(Decimal("100"), Decimal("40")))

    def test_amount_above_the_balance_is_rejected(self):
        self.assertFalse(can_withdraw(Decimal("100"), Decimal("150")))

    def test_zero_amount_is_rejected(self):
        self.assertFalse(can_withdraw(Decimal("100"), Decimal("0")))


if __name__ == "__main__":
    unittest.main()
