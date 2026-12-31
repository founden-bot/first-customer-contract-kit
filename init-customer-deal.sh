#!/usr/bin/env bash
set -euo pipefail

# First Customer Deal Folder & Starter Agreement Generator
# Usage:
#   ./init-customer-deal.sh saas "Acme Software Inc." "Northwind LLC" "$6,000/yr"
#   ./init-customer-deal.sh pilot "Acme Software Inc." "Northwind LLC" "$2,500 pilot"
#   ./init-customer-deal.sh sow "Harbor Studio LLC" "Beacon Retail" "$4,500 fixed"
#   ./init-customer-deal.sh enterprise "Acme Software Inc." "Global Corp" "$18,000/yr"

DEAL="${1:-saas}"
VENDOR="${2:-Your Company Inc.}"
CUSTOMER="${3:-First Customer LLC}"
VALUE="${4:-TBD}"
EFFECTIVE_DATE="${5:-$(date +%Y-%m-%d)}"

SLUG=$(printf '%s' "$CUSTOMER" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+|-+$//g')
SLUG="${SLUG:-customer}"
ROOT_DIR="deal-${DEAL}-${SLUG}-${EFFECTIVE_DATE}"

mkdir -p "$ROOT_DIR"

case "$DEAL" in
  saas|saas-order-form)
    FOLDERS=(
      "01_Draft_Order_Form_and_Redlines"
      "02_Executed_Order_Form_and_MSA"
      "03_DPA_and_Security_Exhibits"
      "04_PO_W9_and_First_Invoice"
    )
    LABEL="B2B SaaS Order Form + MSA"
    ;;
  pilot|paid-pilot)
    FOLDERS=(
      "01_Pilot_Draft_and_Success_Metrics"
      "02_Executed_Pilot_Agreement"
      "03_Pilot_Payment_Receipt"
      "04_Day45_Conversion_Order_Form"
    )
    LABEL="Paid Pilot / Design Partner Agreement"
    ;;
  sow|agency-sow)
    FOLDERS=(
      "01_Proposal_and_Scope_Notes"
      "02_Executed_SOW_and_Deposit_Receipt"
      "03_Change_Orders"
      "04_Final_Handoff_and_Invoice"
    )
    LABEL="Agency / Consulting SOW + Deposit"
    ;;
  enterprise|enterprise-vendor)
    FOLDERS=(
      "01_Customer_Paper_Redlines"
      "02_Executed_MSA_and_Order_Form"
      "03_Executed_NDA_and_DPA"
      "04_Vendor_Onboarding_W9_ACH_PO"
    )
    LABEL="Enterprise Vendor Packet (MSA + NDA + DPA)"
    ;;
  *)
    echo "Unknown deal type: $DEAL (expected: saas, pilot, sow, enterprise)" >&2
    exit 1
    ;;
esac

for folder in "${FOLDERS[@]}"; do
  mkdir -p "$ROOT_DIR/$folder"
  touch "$ROOT_DIR/$folder/.gitkeep"
done

cat > "$ROOT_DIR/DEAL-CHECKLIST.md" <<EOF
# First Customer Deal Packet: ${VENDOR} & ${CUSTOMER}

> Starter checklist only (not legal advice). Review terms with counsel before execution.

- Deal Type: ${LABEL}
- Commercial Value: ${VALUE}
- Effective Date: ${EFFECTIVE_DATE}
- Interactive Order Form / SOW Builder & Free/Trial E-Sign Matcher: https://startupperks.co/tools/first-customer-agreement?utm_source=github&utm_medium=contract-kit&utm_campaign=first-customer-agreement

## Folders Created
EOF

for folder in "${FOLDERS[@]}"; do
  echo "- ${folder}/" >> "$ROOT_DIR/DEAL-CHECKLIST.md"
done

cat >> "$ROOT_DIR/DEAL-CHECKLIST.md" <<EOF

## Pre-Send E-Sign Checklist
- [ ] Confirm Customer exact legal entity name, billing contact, and whether a PO number is required.
- [ ] Set signing order to Customer Authorized Signer first, Founder countersign second.
- [ ] Archive the executed PDF and timestamped audit-trail certificate in the Executed folder.
- [ ] Send your signed vendor Form W-9 and first invoice / deposit link the same day.
EOF

echo "Created first-customer deal scaffold in ./$ROOT_DIR"
