from decimal import Decimal


def can_withdraw(balance: Decimal, amount: Decimal) -> bool:
    return 0 < amount <= balance
