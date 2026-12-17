SELECT COUNT(DISTINCT customer_id) AS total_customers
FROM accounts;

SELECT COUNT(*) AS total_accounts
FROM accounts;

SELECT ROUND(SUM(balance) / 10000000, 2)
AS total_bank_balance_cr
FROM accounts;

SELECT COUNT(*) AS total_transactions
FROM transactions;


SELECT
    SUM(CASE WHEN transaction_type = 'Deposit'
        THEN amount ELSE 0 END) AS total_deposits,

    SUM(CASE WHEN transaction_type = 'Withdrawal'
        THEN amount ELSE 0 END) AS total_withdrawals,

    SUM(CASE WHEN transaction_type = 'Deposit'
        THEN amount
        WHEN transaction_type = 'Withdrawal'
        THEN -amount ELSE 0 END) AS net_cash_flow
FROM transactions;


SELECT
    payment_method,
    COUNT(*) AS total_transactions,
    ROUND(SUM(amount), 2) AS total_amount
FROM transactions
GROUP BY payment_method
ORDER BY total_transactions DESC;


SELECT
    b.branch_name,
    COUNT(a.account_id) AS total_accounts,
    ROUND(SUM(a.balance) / 10000000, 2)
        AS total_balance_cr
FROM branches b
JOIN accounts a
    ON b.branch_id = a.branch_id
GROUP BY b.branch_id, b.branch_name
ORDER BY total_balance_cr DESC
LIMIT 5;


SELECT
    status,
    COUNT(*) AS total_accounts,
    ROUND(COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM accounts), 2)
        AS percentage
FROM accounts
GROUP BY status
ORDER BY total_accounts DESC;


SELECT
    TO_CHAR(transaction_date, 'YYYY-MM') AS month,
    COUNT(*) AS total_transactions,
    ROUND(SUM(amount) / 10000000, 2) AS total_amount_cr
FROM transactions
GROUP BY TO_CHAR(transaction_date, 'YYYY-MM')
ORDER BY total_transactions DESC;


SELECT
    account_type,
    COUNT(*) AS total_accounts,
    ROUND(SUM(balance) / 10000000, 2)
        AS total_balance_cr,
    ROUND(AVG(balance), 2) AS average_balance
FROM accounts
GROUP BY account_type
ORDER BY total_accounts DESC;


SELECT COUNT(*) AS mismatched_accounts
FROM accounts a
LEFT JOIN (
    SELECT
        account_id,
        SUM(CASE
            WHEN transaction_type = 'Deposit' THEN amount
            WHEN transaction_type = 'Withdrawal' THEN -amount
            ELSE 0
        END) AS net_amount
    FROM transactions
    GROUP BY account_id
) t ON a.account_id = t.account_id
WHERE a.balance IS DISTINCT FROM
    (a.opening_balance + COALESCE(t.net_amount, 0));


SELECT
    account_type,
    COUNT(*) AS negative_balance_accounts,
    MIN(balance) AS lowest_balance
FROM accounts
WHERE balance < 0
GROUP BY account_type;


SELECT
    SUM(balance) AS total_balance,
    ROUND(SUM(balance) / 10000000, 2)
        AS total_balance_cr,
    COUNT(CASE WHEN balance < 0 THEN 1 END)
        AS negative_accounts
FROM accounts;