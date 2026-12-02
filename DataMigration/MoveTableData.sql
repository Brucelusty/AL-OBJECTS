/* ============================================================================
   CalMasterways Object ID Renumber - SQL Data Movement Script
   ============================================================================
   Moves data from the OLD-numbered tables (source database - a full SQL
   backup/restore of production, NOT live production itself) into the
   NEW-numbered tables (target database, where the renumbered app has
   already been published fresh/empty).

   WHY THIS WORKS AT THE SQL LEVEL: table field structure is unchanged (only
   the table object's own ID changed - field numbers were never touched), so
   this is a straight row copy from one physical table to another. This
   bypasses BC's AL/license layer entirely - SQL Server itself does not know
   or care about the .bclicense object-range restrictions.

   WHAT THIS SCRIPT DOES NOT KNOW, AND YOU MUST SET BELOW:
     - The exact physical SQL table names. BC generates these from
       Company + Publisher + Extension + Object Name, NOT from the numeric
       object ID - the exact algorithm is internal/version-dependent, so
       this script DISCOVERS the real names at runtime via name search
       rather than assuming a guessed pattern.
     - Your actual company name and database names.

   REQUIRED BEFORE ANY REAL RUN:
     1. Run this ENTIRELY with @DryRun = 1 first (the default).
     2. Review the #Resolution output: every one of the 595 tables must
        show exactly ONE matched source table and ONE matched target table.
        - ZeroMatches: the name-search didn't find it - the object name may
          be truncated/hashed in the physical name; identify it manually.
        - MultipleMatches: more than one physical table matched - narrow the
          search or resolve manually before proceeding.
     3. Only after every row resolves cleanly, set @DryRun = 0 and re-run.
     4. Run against a TEST copy first. Never point @SourceDB or the target
        connection at live production for the real run.
   ============================================================================ */

SET NOCOUNT ON;

-------------------------------------------------------------------------------
-- 1) CONFIGURE THESE for your environment before running
-------------------------------------------------------------------------------
DECLARE @DryRun BIT = 1;                                   -- 1 = report only, 0 = actually copy data
DECLARE @SourceDB SYSNAME = N'CalMasterways_OLD_RESTORE';   -- <-- restored copy of production, NOT live prod
DECLARE @CompanyName NVARCHAR(30) = N'YourCompanyName';     -- <-- exact BC company name (case/spacing must match)

-- This script must run FROM the TARGET database connection (where the new
-- renumbered app is already published). It reaches the source via 3-part
-- naming, so @SourceDB must be on the SAME SQL Server instance. If source
-- and target are on different servers, set up a Linked Server first and
-- qualify @SourceDB as [LinkedServerName].[DatabaseName] throughout.

-------------------------------------------------------------------------------
-- 2) The object list: (AL Object Name, Old Table Id, New Table Id)
-------------------------------------------------------------------------------
IF OBJECT_ID('tempdb..#TableMap') IS NOT NULL DROP TABLE #TableMap;
CREATE TABLE #TableMap (
    RowNo INT IDENTITY(1,1) PRIMARY KEY,
    ObjectName NVARCHAR(250) NOT NULL,
    OldTableId INT NOT NULL,
    NewTableId INT NOT NULL
);

INSERT INTO #TableMap (ObjectName, OldTableId, NewTableId) VALUES
(N'Receipt Header', 52188425, 50000),
(N'Document Line', 52188426, 50001),
(N'Payment & Receipt Types', 52188427, 50002),
(N'Payment Header', 52188428, 50003),
(N'Information Base.', 52188429, 50004),
(N'Member Buffer', 52188430, 50005),
(N'Loans', 52188431, 50006),
(N'Approval Tracker', 52188432, 50007),
(N'Product Setup', 52188433, 50008),
(N'SMS Messages', 52188434, 50009),
(N'Member Changes', 52188435, 50010),
(N'Sasra Categorization', 52188436, 50011),
(N'Loan Appraisal', 52188437, 50012),
(N'Loan Charges', 52188438, 50013),
(N'SACCO Categorization', 52188439, 50014),
(N'Loan Disbursement Header', 52188440, 50015),
(N'Collateral Buffer.', 52188441, 50016),
(N'Partial Disbursement Schedule', 52188442, 50017),
(N'Dummy Staff', 52188443, 50018),
(N'HR Training Feedback Form', 52188444, 50019),
(N'Member Batching', 52188445, 50020),
(N'Member Accounts', 52188446, 50021),
(N'Job-Journal Line', 52188447, 50022),
(N'Mandate', 52188448, 50023),
(N'Other Committments Clearance', 52188449, 50024),
(N'Loan Security', 52188450, 50025),
(N'Appraisal Salary Details', 52188451, 50026),
(N'Monthly Checkoff Header', 52188452, 50027),
(N'Monthly Checkoff Buffer', 52188453, 50028),
(N'Monthly Checkoff Lines', 52188454, 50029),
(N'Loan Top Up', 52188455, 50030),
(N'Monthly Advice', 52188456, 50031),
(N'Sacco Setup', 52188457, 50032),
(N'Dividends Progression', 52188458, 50033),
(N'County', 52188459, 50034),
(N'Loan Collateral Setup', 52188460, 50035),
(N'Dividend Posting', 52188461, 50036),
(N'Loan Collateral Register', 52188462, 50037),
(N'Loan Changes', 52188463, 50038),
(N'Teller Transaction', 52188464, 50039),
(N'Defaulter Loan Recovery', 52188465, 50040),
(N'Member Exit', 52188466, 50041),
(N'CRB Lines', 52188467, 50042),
(N'File Management Lines', 52188468, 50043),
(N'Micro Credit Transactions', 52188469, 50044),
(N'Micro Credit Transaction Lines', 52188470, 50045),
(N'Standing Order Header', 52188471, 50046),
(N'Standing Order Lines', 52188472, 50047),
(N'Standing Order Register.', 52188473, 50048),
(N'EFT Header', 52188474, 50049),
(N'EFT Lines.', 52188475, 50050),
(N'Account Transfers', 52188476, 50051),
(N'Source Account Transfer', 52188477, 50052),
(N'Destination Account Transfers', 52188478, 50053),
(N'Overdraft Header', 52188479, 50054),
(N'Loan Product Charges.', 52188480, 50055),
(N'Loan Repayment Schedule', 52188481, 50056),
(N'Salary Header', 52188482, 50057),
(N'Salary Lines', 52188483, 50058),
(N'Savings Interest Buffer', 52188484, 50059),
(N'Charges.', 52188485, 50060),
(N'Staggered Lines.', 52188486, 50061),
(N'Staggered Header.', 52188487, 50062),
(N'Member Registration', 52188488, 50063),
(N'Next of Kin.', 52188489, 50064),
(N'Member Images', 52188490, 50065),
(N'Account Signatories.', 52188491, 50066),
(N'Default Savings Products.', 52188492, 50067),
(N'Member Accounts Application', 52188493, 50068),
(N'Fixed Deposit Accounts', 52188494, 50069),
(N'FD Types', 52188495, 50070),
(N'FD Interest Rates', 52188496, 50071),
(N'Defaulter Recovery Lines', 52188497, 50072),
(N'Security Sub.', 52188498, 50073),
(N'Security Sub. Lines', 52188499, 50074),
(N'Loan Interest Buffer', 52188500, 50075),
(N'Transaction Charges Lines', 52188501, 50076),
(N'Transaction Charges', 52188502, 50077),
(N'SMS Charges', 52188503, 50078),
(N'Member Exit Notice', 52188504, 50079),
(N'Banking User Setup', 52188505, 50080),
(N'Coinage', 52188506, 50081),
(N'Denominations', 52188507, 50082),
(N'Cheque Types', 52188508, 50083),
(N'Bankers Cheque Application', 52188509, 50084),
(N'Bankers Cheque Register', 52188510, 50085),
(N'Cheque Setup', 52188511, 50086),
(N'Teller Lines', 52188512, 50087),
(N'Cheque Return Codes', 52188513, 50088),
(N'Cheque Book Application', 52188514, 50089),
(N'Bank Codes', 52188515, 50090),
(N'Bank Branches', 52188516, 50091),
(N'Collateral Collection', 52188517, 50092),
(N'Loan Witness', 52188518, 50093),
(N'Non-Member Listing', 52188519, 50094),
(N'Relationship', 52188520, 50095),
(N'Daily Trans-Buffer', 52188521, 50096),
(N'Product Trans. Analysis', 52188522, 50097),
(N'Imprest Header', 52188523, 50098),
(N'Imprest Lines', 52188524, 50099),
(N'Imprest Surrender Header', 52188525, 50100),
(N'Imprest Surrender Lines', 52188526, 50101),
(N'Loans Buffer.', 52188527, 50102),
(N'Loans Penalty Buffer', 52188528, 50103),
(N'Job Titles', 52188529, 50104),
(N'Share Capital Nos', 52188530, 50105),
(N'Collateral Buffer1', 52188531, 50106),
(N'Dummy Upload Mpesa Nos', 52188532, 50107),
(N'Deposit Return Buffer', 52188533, 50108),
(N'User Access Logs', 52188534, 50109),
(N'Schedule of Properties', 52188535, 50110),
(N'Member Property Codes', 52188536, 50111),
(N'SACCO Categories Audit', 52188537, 50112),
(N'Sacco Category _New', 52188538, 50113),
(N'Matatu Transactions', 52188539, 50114),
(N'Agent List', 52188540, 50115),
(N'Agent Transactions', 52188541, 50116),
(N'Employment Sections', 52188542, 50117),
(N'Auto Reversal Entry', 52188543, 50118),
(N'Coop ATM Charges', 52188544, 50119),
(N'Cheque Book Application_', 52188545, 50120),
(N'Cheque Issue Lines_', 52188546, 50121),
(N'Cheque Receipts_', 52188547, 50122),
(N'Cheques Register_', 52188548, 50123),
(N'Cheque Return Codes_', 52188549, 50124),
(N'Inward file Buffer_', 52188550, 50125),
(N'Refference Number_', 52188551, 50126),
(N'Cheque Set Up_', 52188552, 50127),
(N'Data Translation', 52188553, 50128),
(N'Cheque Book Transactions', 52188554, 50129),
(N'Board P9 Buffer', 52188555, 50130),
(N'Payroll Codes', 52188556, 50131),
(N'Payroll Rates', 52188557, 50132),
(N'Payroll Posting Group', 52188558, 50133),
(N'Payroll Periods', 52188559, 50134),
(N'NHIF', 52188560, 50135),
(N'PAYE', 52188561, 50136),
(N'Staff Payroll Details', 52188562, 50137),
(N'Payroll Employee Transactions', 52188563, 50138),
(N'Payroll Period Transactions', 52188564, 50139),
(N'Payroll P9 Buffer', 52188565, 50140),
(N'Payroll Arrears', 52188566, 50141),
(N'Payroll Bank Remittance', 52188567, 50142),
(N'Payroll Remittance Accounts', 52188568, 50143),
(N'HR Leave Carry Allocation.', 52188569, 50144),
(N'HR Leave Types.', 52188570, 50145),
(N'HR Leave Application.', 52188571, 50146),
(N'HR Leave Journal Template.', 52188572, 50147),
(N'HR Leave Journal Batch.', 52188573, 50148),
(N'HR Leave Periods.', 52188574, 50149),
(N'HR Leave Register.', 52188575, 50150),
(N'HR Leave Ledger Entries.', 52188576, 50151),
(N'HR Leave Attachments.', 52188577, 50152),
(N'HR Leave Family Groups.', 52188578, 50153),
(N'HR Leave Family Employees.', 52188579, 50154),
(N'HR Leave Reimbursement.', 52188580, 50155),
(N'HR Leave Journal Line.', 52188581, 50156),
(N'HR Appraisal Objectives', 52188582, 50157),
(N'HR Leave Calendar.', 52188583, 50158),
(N'HR Leave Calendar Lines.', 52188584, 50159),
(N'HR Non Working Days & Dates.', 52188585, 50160),
(N'Journal Line Dimension', 52188586, 50161),
(N'Coop Setup', 52188587, 50162),
(N'Coop ATM Transaction', 52188588, 50163),
(N'Coop Transaction Codes', 52188589, 50164),
(N'Budget Control Setup', 52188590, 50165),
(N'Committment', 52188591, 50166),
(N'RFQ Header', 52188592, 50167),
(N'RFQ Line', 52188593, 50168),
(N'RFQ Vendors', 52188594, 50169),
(N'RFQ Parameters', 52188595, 50170),
(N'Quote Specifications', 52188596, 50171),
(N'Quote Specification Lines', 52188597, 50172),
(N'Sacco Cues', 52188598, 50173),
(N'Ordinary Cheque Register', 52188599, 50174),
(N'Inter-Bank Transfers', 52188600, 50175),
(N'MBanking Upload Transactions', 52188601, 50176),
(N'MBanking Setup', 52188602, 50177),
(N'Safcom Charges', 52188603, 50178),
(N'Sky SMS', 52188604, 50179),
(N'Mpesa Manual Upload', 52188605, 50180),
(N'Mbanking Logs', 52188606, 50181),
(N'Sacco Logs', 52188607, 50182),
(N'Mobile Withdrawal Buffer', 52188608, 50183),
(N'Mobile Loan Transactions', 52188609, 50184),
(N'USSD Auth', 52188610, 50185),
(N'Pin Change Log', 52188611, 50186),
(N'Dummy Upload Collateral', 52188612, 50187),
(N'HR Departments', 52188613, 50188),
(N'Dummy Update Date of Emp.', 52188614, 50189),
(N'Member SMS', 52188615, 50190),
(N'Status Change Permissions', 52188616, 50191),
(N'Deposit Bands', 52188617, 50192),
(N'MBanking Applications', 52188618, 50193),
(N'MBanking Lines', 52188619, 50194),
(N'Mobile Loan Analysis', 52188620, 50195),
(N'SpotCash Setup', 52188621, 50196),
(N'Sky Black-Listed Phone Nos', 52188622, 50197),
(N'Sky Black-Listed Account Nos', 52188623, 50198),
(N'Sky Black-Listed Names', 52188624, 50199),
(N'Sky Safcom Corporate Charges', 52188625, 50200),
(N'Sky SMS Messages', 52188626, 50201),
(N'Sky PIN Change Log', 52188627, 50202),
(N'Sky Staggered Charges', 52188628, 50203),
(N'Sky Virtual Member', 52188629, 50204),
(N'SpotCash Agency Setup', 52188630, 50205),
(N'Sky', 52188631, 50206),
(N'Sky Mobile Loans', 52188632, 50207),
(N'Offset Appraisal', 52188633, 50208),
(N'Dummy Mobile Loans', 52188634, 50209),
(N'Dummy Loans', 52188635, 50210),
(N'Dummy Transactions', 52188636, 50211),
(N'Dummy Deposits', 52188637, 50212),
(N'Dummy Withdrawals', 52188638, 50213),
(N'Dummy Bank Transfer', 52188639, 50214),
(N'MemberBalancesFromOld', 52188640, 50215),
(N'Sasra - Annex 1 Tabke 1', 52188641, 50216),
(N'Sasra - Annex 1 Table 2', 52188642, 50217),
(N'Sasra - Annex 1 Table 3', 52188643, 50218),
(N'Dummy Staff HR', 52188644, 50219),
(N'Treasury/Teller Transactions', 52188645, 50220),
(N'Dividend Simulation Header', 52188646, 50221),
(N'Dividend Simulation Lines', 52188647, 50222),
(N'Portal Announcements', 52188648, 50223),
(N'Portal Auth', 52188649, 50224),
(N'Portal Change Request', 52188650, 50225),
(N'Portal Guarantors', 52188651, 50226),
(N'Portal KYC', 52188652, 50227),
(N'Portal Loans', 52188653, 50228),
(N'Portal Setup', 52188654, 50229),
(N'Portal Uploads', 52188655, 50230),
(N'CustomTempBlob', 52188656, 50231),
(N'DashBoard', 52188657, 50232),
(N'Dashboard Lines', 52188658, 50233),
(N'Top Balances', 52188659, 50234),
(N'Exposure', 52188660, 50235),
(N'Member Exit Beneficiary', 52188661, 50236),
(N'Loan Statement Buffer', 52188662, 50237),
(N'Sasra Main Sector', 52188663, 50238),
(N'Sasra Sectorial Level 1', 52188664, 50239),
(N'Sasra Sectorial Level 2', 52188665, 50240),
(N'Member Class', 52188666, 50241),
(N'Monthly Advice Header', 52188667, 50242),
(N'Statement Buffer', 52188668, 50243),
(N'File Movement Log', 52188669, 50244),
(N'File Movement', 52188670, 50245),
(N'Coop ATM  Setup', 52188671, 50246),
(N'Registration Commissions', 52188672, 50247),
(N'Dividend Periods', 52188673, 50248),
(N'Nominee', 52188674, 50249),
(N'Loan Appraisal Check', 52188675, 50250),
(N'Member Payslip', 52188676, 50251),
(N'Loan Paybill Keywords', 52188677, 50252),
(N'Member Salary Appraisal', 52188678, 50253),
(N'Appraisal Top Up', 52188679, 50254),
(N'Sky Alerts', 52188680, 50255),
(N'Sky Black-Listed ID Nos', 52188681, 50256),
(N'Sky Mobile Loan Black-List', 52188682, 50257),
(N'Sky Mobile Nos', 52188683, 50258),
(N'Sky Mobile Setup.', 52188684, 50259),
(N'Sky Permissions', 52188685, 50260),
(N'Sky PIN Change Log.', 52188686, 50261),
(N'Sacco Journal Header', 52188687, 50262),
(N'Sky Transactions.', 52188688, 50263),
(N'Transactions Buffer', 52188689, 50264),
(N'Defaulter Recovery Buffer', 52188690, 50265),
(N'Sky USSD Auth', 52188691, 50266),
(N'Mobile Loan Guarantors', 52188692, 50267),
(N'Sacco Journal Line', 52188693, 50268),
(N'Mbanking Nos Send Pin', 52188694, 50269),
(N'ATM Applications', 52188695, 50270),
(N'ATM Linking Applications', 52188696, 50271),
(N'ATM Card Types', 52188697, 50272),
(N'ATM Linking  Statistics', 52188698, 50273),
(N'HR Vehicle List', 52188699, 50274),
(N'HR Transport Application', 52188700, 50275),
(N'Vehicle Class Category', 52188701, 50276),
(N'Additional Approvers', 52188702, 50277),
(N'Approval Templates', 52188703, 50278),
(N'Approval Code', 52188704, 50279),
(N'Approval Setup', 52188705, 50280),
(N'Member Change Buffer', 52188706, 50281),
(N'Member Change Log', 52188707, 50282),
(N'Business Monthly Income', 52188708, 50283),
(N'Dividend Instructions', 52188709, 50284),
(N'Mbanking Notifications', 52188710, 50285),
(N'Mobile Registrations', 52188711, 50286),
(N'Spotcash Transactions', 52188712, 50287),
(N'Mbanking Eloan Logs', 52188713, 50288),
(N'Avg Deposits Helper', 52188714, 50289),
(N'Legacy Loans', 52188715, 50290),
(N'DMS Endpoints', 52188716, 50291),
(N'IBT Header', 52188717, 50292),
(N'IBT Lines', 52188718, 50293),
(N'HR Appraisal Line', 52188719, 50294),
(N'Agent Applications', 52188720, 50295),
(N'Agent Biometric Data', 52188721, 50296),
(N'Sky Agency Auth', 52188722, 50297),
(N'Sky Agency Companies', 52188723, 50298),
(N'Sky Agency Devices', 52188724, 50299),
(N'Sky Agency Setup', 52188725, 50300),
(N'Sky Agents Transactions', 52188726, 50301),
(N'Agency Setup', 52188727, 50302),
(N'Sky Agent Transfer', 52188728, 50303),
(N'Sky Search Options', 52188729, 50304),
(N'Agent Tarriff Header', 52188730, 50305),
(N'Agent Tariff Details', 52188731, 50306),
(N'Virtual Member Reg Buffer', 52188732, 50307),
(N'Virtual Member Reg Images', 52188733, 50308),
(N'Spotcash Agency Transactions', 52188734, 50309),
(N'IFRS-9 Model', 52188735, 50310),
(N'Posted Cashbook Lines', 52188736, 50311),
(N'Posted Bank Rec', 52188737, 50312),
(N'Posted Bank Acc. Recon. Line', 52188738, 50313),
(N'Posted Bank Acc. Recon Line Ne', 52188739, 50314),
(N'Mzawadi Registrations', 52188740, 50315),
(N'Mzawadi Rewards', 52188741, 50316),
(N'NSSF', 52188742, 50317),
(N'Salary Posting', 52188743, 50318),
(N'FOSA Interest Header', 52188744, 50319),
(N'FOSA Interest Lines', 52188745, 50320),
(N'FOSA Interest Buffer', 52188746, 50321),
(N'Salary Expected Deductions', 52188747, 50322),
(N'ClockIn Timesheet', 52188748, 50323),
(N'GL Balances', 52188749, 50324),
(N'STO Recovery Priority', 52188750, 50325),
(N'Loan Repayment Schedule II', 52188751, 50326),
(N'M-Dividend Progression', 52188752, 50327),
(N'Loans Defaulter Notices', 52188753, 50328),
(N'Unqualified For Dividend Adv', 52188754, 50329),
(N'PR Salary Advance', 52188755, 50330),
(N'Staff Loan Buffer', 52188756, 50331),
(N'Fuliza', 52188757, 50332),
(N'Fuuza Interest Buffer', 52188758, 50333),
(N'Fuuza Testing Accounts', 52188759, 50334),
(N'Suspend Interest Accounts', 52188760, 50335),
(N'Credit Ledger Entry', 52188761, 50336),
(N'Savings Ledger Entry', 52188762, 50337),
(N'Members', 52188763, 50338),
(N'Savings Accounts', 52188764, 50339),
(N'Credit Accounts', 52188765, 50340),
(N'BBF Entitlement Header', 52188766, 50341),
(N'BBF Entitlement Lines', 52188767, 50342),
(N'BBF Entitlement', 52188768, 50343),
(N'Loan Repayment Property', 52188769, 50344),
(N'Loan Repay Mode', 52188770, 50345),
(N'Budgetary Control Setup', 52188771, 50346),
(N'Staff Claims Header', 52188772, 50347),
(N'Staff Claim Lines', 52188773, 50348),
(N'Staff Advance Header', 52188774, 50349),
(N'Staff Advance Lines', 52188775, 50350),
(N'Staff Advance Surrender Header', 52188776, 50351),
(N'Staff Advanc Surrender Details', 52188777, 50352),
(N'Registration Commissions Setup', 52188778, 50353),
(N'Employement Sectors', 52188779, 50354),
(N'Cheque Dispatch', 52188780, 50355),
(N'Loan Sub. Types', 52188781, 50356),
(N'Property Codes', 52188782, 50357),
(N'Member Class Codes', 52188783, 50358),
(N'Masterways Advice2', 52188784, 50359),
(N'Checkoff Lines-Distributed', 52188785, 50360),
(N'Checkoff Header-Distributed', 52188786, 50361),
(N'SMSMessages', 52188787, 50362),
(N'Customer Products', 52188788, 50363),
(N'Reversal Reasons', 52188789, 50364),
(N'Board Committees', 52188790, 50365),
(N'Board Committee Members', 52188791, 50366),
(N'Committee Approval Entry', 52188792, 50367),
(N'Loan Documents', 52188793, 50368),
(N'General Loan Documents', 52188794, 50369),
(N'Product Loan Documents', 52188795, 50370),
(N'Attachment Documents', 52188796, 50371),
(N'Portal Chats', 52188797, 50372),
(N'Portal Application Documents', 52188798, 50373),
(N'Portal Member Registration', 52188799, 50374),
(N'Portal Registration Attempt', 52188800, 50375),
(N'New Next of Kin.', 52188801, 50376),
(N'Membership Attachments', 52188802, 50377),
(N'AGM OTP SMS', 52188803, 50378),
(N'Attendance Register', 52188804, 50379),
(N'Custom SMTP Setup', 52188805, 50380),
(N'Witness Details', 52188806, 50381),
(N'SubCounty', 52188807, 50382),
(N'CountyPortal', 52188808, 50383),
(N'Locations', 52188809, 50384),
(N'Unit Stations', 52188810, 50385),
(N'Unit Designation', 52188811, 50386),
(N'Relationship Types', 52188812, 50387),
(N'Savings Goals', 52188813, 50388),
(N'Meeting Attendance Header', 52188814, 50389),
(N'Meeting Attendance Lines', 52188815, 50390),
(N'Portal Loan Witness', 52188816, 50391),
(N'Member Notifications', 52188817, 50392),
(N'Security Log', 52188818, 50393),
(N'Member Beneficiaries', 52188819, 50394),
(N'Portal Mbanking Questions', 52188820, 50395),
(N'Member Security Questions', 52188821, 50396),
(N'Portal Top Up', 52188822, 50397),
(N'Share Trading Setup', 52188823, 50398),
(N'Share Trading Header', 52188824, 50399),
(N'Share Trading Match', 52188825, 50400),
(N'Account Signatories', 52188826, 50401),
(N'Banker Cheque Register', 52188827, 50402),
(N'OLD Member', 52188828, 50403),
(N'Interest Buffer', 52188829, 50404),
(N'Loan Guarantors', 52188830, 50405),
(N'Banks', 52188831, 50406),
(N'Dividend Advance', 52188832, 50407),
(N'Old Loans', 52188833, 50408),
(N'Standing Orders', 52188834, 50409),
(N'MPESA Application Details', 52188835, 50410),
(N'MPESA Applications', 52188836, 50411),
(N'Next of Kin BOSA', 52188837, 50412),
(N'prEmployee P9 Info', 52188838, 50413),
(N'SACCO Account', 52188839, 50414),
(N'Suspended Interest', 52188840, 50415),
(N'ATM Card Applications', 52188841, 50416),
(N'prEmployee Transactions', 52188842, 50417),
(N'ATM Transactions', 52188843, 50418),
(N'Transactions- CBS', 52188844, 50419),
(N'MPESA Transactions', 52188845, 50420),
(N'Dividend Advance - Defaulter', 52188846, 50421),
(N'Dividend Ledger Entry', 52188847, 50422),
(N'Member Ledger Entry', 52188848, 50423),
(N'Salary Processing Buffer', 52188849, 50424),
(N'Receipts Processing Lines', 52188850, 50425),
(N'Receipts Processing Header', 52188851, 50426),
(N'Uploads Update', 52188852, 50427),
(N'HR Setup.', 52188853, 50428),
(N'Bulk SMS Header', 52188854, 50429),
(N'Salary Processing Header', 52188855, 50430),
(N'CRB Main Data', 52188856, 50431),
(N'Mbanking Transactions', 52188857, 50432),
(N'Bulk SMS Lines', 52188858, 50433),
(N'Loan Disbursement Lines', 52188859, 50434),
(N'Loans Offet List', 52188860, 50435),
(N'Loan Notification Log', 52188861, 50436),
(N'OLD P9 Info', 52188862, 50437),
(N'SaccoAccounts', 52188863, 50438),
(N'SaccoLoans', 52188864, 50439),
(N'UPG_Members', 52188865, 50440),
(N'UPG_Member Balances', 52188866, 50441),
(N'UPG_Loans', 52188867, 50442),
(N'UPG_Loan Guarantors', 52188868, 50443),
(N'UPG_Vendors', 52188869, 50444),
(N'UPG_Loan Collateral', 52188870, 50445),
(N'UPG_Customers', 52188871, 50446),
(N'UPG_STO', 52188872, 50447),
(N'Payslip Data', 52188873, 50448),
(N'UPGX HR Employee Transfer', 52188874, 50449),
(N'Update Junior', 52188875, 50450),
(N'FDR Import', 52188876, 50451),
(N'Update Branch Codes', 52188877, 50452),
(N'Update PRD Details', 52188878, 50453),
(N'Update Bank Details', 52188879, 50454),
(N'Member Balances', 52188880, 50455),
(N'New Nos', 52188881, 50456),
(N'Missing Nos', 52188882, 50457),
(N'RFQ Vendors Quotations', 52188883, 50458),
(N'Store Requisition Header', 52188884, 50459),
(N'Store Requisition Lines', 52188885, 50460),
(N'Company Vehicles', 52189269, 50461),
(N'HR Job Responsiblities', 52189270, 50462),
(N'HR Jobs', 52189271, 50463),
(N'HR Job Requirements', 52189272, 50464),
(N'HR Job Occupations', 52189273, 50465),
(N'HR Job Qualifications', 52189274, 50466),
(N'HR Job Applications', 52189275, 50467),
(N'HR Job Training Needs', 52189276, 50468),
(N'HR Appraisal Ledger Entries', 52189277, 50469),
(N'HR Appraisal Period', 52189278, 50470),
(N'HR Company Targets Header', 52189279, 50471),
(N'HR Succession Job Rotation', 52189280, 50472),
(N'HR Employee Kin', 52189281, 50473),
(N'HR Employee Requisitions', 52189282, 50474),
(N'HR Employee Qualifications', 52189283, 50475),
(N'HR Employee Exit Interviews', 52189284, 50476),
(N'HR Employee SIC Numbers', 52189285, 50477),
(N'HR Employee Course Comp.', 52189286, 50478),
(N'HR Employee Attachments', 52189287, 50479),
(N'HR Employee Grievance', 52189288, 50480),
(N'HR Individual Target Line', 52189289, 50481),
(N'HR Company Target Line', 52189290, 50482),
(N'HR Employee Course of Study', 52189291, 50483),
(N'HR Employees Supervisees', 52189292, 50484),
(N'HR Leave Types', 52189294, 50485),
(N'HR Leave Register', 52189299, 50486),
(N'HR Leave Attachments', 52189301, 50487),
(N'HR Leave Family Groups', 52189302, 50488),
(N'HR Leave Family Employees', 52189303, 50489),
(N'HR Leave Planner Header', 52189305, 50490),
(N'HR Leave Planner Lines', 52189306, 50491),
(N'HR Applicant Qualifications', 52189308, 50492),
(N'HR Applicant Referees', 52189309, 50493),
(N'HR Applicant Hobbies', 52189310, 50494),
(N'HR Shortlisted Applicants', 52189311, 50495),
(N'HR E-Mail Parameters', 52189312, 50496),
(N'HR Lookup Values', 52189315, 50497),
(N'HR Non Working Days & Dates', 52189317, 50498),
(N'HR Commitee Members', 52189318, 50499),
(N'HR Committees', 52189319, 50500),
(N'HR Policies', 52189320, 50501),
(N'HR Company Attachments', 52189321, 50502),
(N'HR OSIncident', 52189322, 50503),
(N'HR OSAccident Incident Line', 52189323, 50504),
(N'HR OSAccident', 52189324, 50505),
(N'HR OSAccident Line', 52189325, 50506),
(N'HR OSMeasure Line', 52189326, 50507),
(N'HR OSSafety Checklist', 52189327, 50508),
(N'HR OSSafety Rules', 52189328, 50509),
(N'HR OSInjured Person', 52189329, 50510),
(N'HR OSInvestigation', 52189330, 50511),
(N'HR Disciplinary Cases', 52189331, 50512),
(N'HR Transport Allocation Lines', 52189332, 50513),
(N'HR Transport Allocations Head', 52189333, 50514),
(N'HR Transport Requisition Head', 52189334, 50515),
(N'HR Transport Requisition Lines', 52189335, 50516),
(N'HR Succession Training Needs', 52189336, 50517),
(N'HR Succession Requirements', 52189337, 50518),
(N'HR Disciplinary Actions', 52189338, 50519),
(N'HR Employee Transfer Header', 52189339, 50520),
(N'HR Employee Transfer Lines', 52189340, 50521),
(N'HR Asset Transfer Header', 52189341, 50522),
(N'HR Asset Transfer Lines', 52189342, 50523),
(N'HR Training App Header', 52189343, 50524),
(N'HR Training Needs', 52189344, 50525),
(N'HR Training Cost', 52189345, 50526),
(N'HR Training App Lines', 52189346, 50527),
(N'HR Training Bonding Conditions', 52189347, 50528),
(N'HR Exit Training Bonding', 52189348, 50529),
(N'HR Individual Targets Header', 52189349, 50530),
(N'HR Medical Schemes', 52189350, 50531),
(N'HR Medical Scheme Members', 52189351, 50532),
(N'HR Medical Claims', 52189352, 50533),
(N'HR Jobs to Succeed', 52189353, 50534),
(N'HR Employee Confirmation', 52189354, 50535),
(N'HR Promo. Recommend Header', 52189355, 50536),
(N'HR Promo. Recommend Lines', 52189356, 50537),
(N'HR Professional body Header', 52189357, 50538),
(N'HR Professional Bodies Lines', 52189358, 50539),
(N'HR Appraissal Training', 52189359, 50540),
(N'HR Medical Overexpenditure', 52189360, 50541),
(N'HR Succession Employee', 52189361, 50542),
(N'HR Succession Comments', 52189362, 50543),
(N'HR Employee Qualification Gaps', 52189363, 50544),
(N'HR Position Forecasting Header', 52189364, 50545),
(N'HR Appraisal Header', 52189365, 50546),
(N'HR Appraisal Lines', 52189366, 50547),
(N'HR 360 Appraisal Lines - JS', 52189367, 50548),
(N'HR Appraisal Company Target', 52189368, 50549),
(N'HR Perspectives Setup', 52189369, 50550),
(N'Salary Grades', 52189371, 50551),
(N'Leave Allowances', 52189372, 50552),
(N'HR Qualitative Appraisal Line', 52189374, 50553),
(N'HR Qualitative Appraisal', 52189377, 50554),
(N'HRDisciplinary Appeal', 52189379, 50555),
(N'HRDisciplinary Case Withdrawal', 52189380, 50556),
(N'HR Appraisal Journal Line', 52189381, 50557),
(N'HR BSC Register', 52189382, 50558),
(N'HR Employment History', 52189383, 50559),
(N'HR Appraisal Journal Batch', 52189384, 50560),
(N'HR Appraisal Journal Template', 52189385, 50561),
(N'HR Interview Details', 52189386, 50562),
(N'HR Job Interview', 52189387, 50563),
(N'HR Hiring Criteria', 52189388, 50564),
(N'HR Induction Schedule', 52189389, 50565),
(N'HR Staff  Induction', 52189390, 50566),
(N'HR Dept. Responsibilities', 52189391, 50567),
(N'HR Company Activities', 52189392, 50568),
(N'HR Activity Participants', 52189393, 50569),
(N'HR Employee Separation', 52189394, 50570),
(N'HR Shortlisting Panel', 52189395, 50571),
(N'HR Officer Cue', 52189396, 50572),
(N'HR Disciplinary Cases NCA', 52189397, 50573),
(N'HR Manager Cue', 52189398, 50574),
(N'HR Batches', 52189400, 50575),
(N'HR Car Loan Setup', 52189402, 50576),
(N'HR Approvals Set Up', 52189403, 50577),
(N'HR Movement Tracker', 52189404, 50578),
(N'HR File Movement Tracker', 52189405, 50579),
(N'HR Overtime Header', 52189407, 50580),
(N'HR Overtime Lines', 52189408, 50581),
(N'HR Overtime Rates', 52189410, 50582),
(N'PR Email Status', 52189411, 50583),
(N'HR Overtime Ledger Entries', 52189412, 50584),
(N'HR Employee Bank Accounts', 52189413, 50585),
(N'HR Bank Summary', 52189414, 50586),
(N'HR Employee Competence', 52189415, 50587),
(N'HR Employee Login Management', 52189416, 50588),
(N'HR Shift Management', 52189417, 50589),
(N'HR Shift Schedule Header', 52189418, 50590),
(N'HR Shift Schedule Lines', 52189419, 50591),
(N'HR Shift Assignment', 52189420, 50592),
(N'HR Heads of Departments', 52189421, 50593),
(N'HR Job Related Requirements', 52189422, 50594);

-------------------------------------------------------------------------------
-- 3) Escaped search pattern per object name (names contain literal '_' and
--    possibly other LIKE wildcard characters - must escape or matches are
--    unreliable, e.g. 'Sacco Category _New' would otherwise match anything
--    with any single character where the underscore is).
-------------------------------------------------------------------------------
ALTER TABLE #TableMap ADD EscapedName AS
    (REPLACE(REPLACE(REPLACE(ObjectName, N'[', N'\['), N'%', N'\%'), N'_', N'\_'));

-------------------------------------------------------------------------------
-- 4) Discover the physical table name in SOURCE and TARGET by matching
--    company name + escaped object name. Reports match counts so ambiguous
--    or missing matches are visible BEFORE any data moves.
-------------------------------------------------------------------------------
IF OBJECT_ID('tempdb..#Resolution') IS NOT NULL DROP TABLE #Resolution;
CREATE TABLE #Resolution (
    RowNo INT,
    ObjectName NVARCHAR(250),
    OldTableId INT,
    NewTableId INT,
    SourcePhysicalName NVARCHAR(300) NULL,
    SourceMatchCount INT,
    TargetPhysicalName NVARCHAR(300) NULL,
    TargetMatchCount INT
);

DECLARE @Sql NVARCHAR(MAX) = N'
INSERT INTO #Resolution (RowNo, ObjectName, OldTableId, NewTableId, SourcePhysicalName, SourceMatchCount, TargetPhysicalName, TargetMatchCount)
SELECT
    tm.RowNo, tm.ObjectName, tm.OldTableId, tm.NewTableId,
    src.PhysicalName, ISNULL(src.MatchCount, 0),
    tgt.PhysicalName, ISNULL(tgt.MatchCount, 0)
FROM #TableMap tm
OUTER APPLY (
    SELECT TOP 1 QUOTENAME(t.name) AS PhysicalName, c.MatchCount
    FROM ' + QUOTENAME(@SourceDB) + N'.sys.tables t
    CROSS APPLY (
        SELECT COUNT(*) AS MatchCount
        FROM ' + QUOTENAME(@SourceDB) + N'.sys.tables t2
        WHERE t2.name LIKE N''%'' + tm.EscapedName + N''%'' ESCAPE N''\''
          AND t2.name LIKE N''%'' + @CompanyName + N''%''
    ) c
    WHERE t.name LIKE N''%'' + tm.EscapedName + N''%'' ESCAPE N''\''
      AND t.name LIKE N''%'' + @CompanyName + N''%''
) src
OUTER APPLY (
    SELECT TOP 1 QUOTENAME(t.name) AS PhysicalName, c.MatchCount
    FROM sys.tables t
    CROSS APPLY (
        SELECT COUNT(*) AS MatchCount
        FROM sys.tables t2
        WHERE t2.name LIKE N''%'' + tm.EscapedName + N''%'' ESCAPE N''\''
          AND t2.name LIKE N''%'' + @CompanyName + N''%''
    ) c
    WHERE t.name LIKE N''%'' + tm.EscapedName + N''%'' ESCAPE N''\''
      AND t.name LIKE N''%'' + @CompanyName + N''%''
) tgt;';

EXEC sp_executesql @Sql, N'@CompanyName NVARCHAR(30)', @CompanyName = @CompanyName;

-------------------------------------------------------------------------------
-- 5) REPORT: review this before doing anything else. Every row must show
--    SourceMatchCount = 1 AND TargetMatchCount = 1. Anything else needs
--    manual investigation (open SSMS, search the table list by hand for
--    that object name, and fix up the resolution manually) before proceeding.
-------------------------------------------------------------------------------
SELECT
    ObjectName, OldTableId, NewTableId,
    SourcePhysicalName, SourceMatchCount,
    TargetPhysicalName, TargetMatchCount,
    CASE
        WHEN SourceMatchCount = 0 THEN 'MISSING IN SOURCE - resolve manually'
        WHEN SourceMatchCount > 1 THEN 'AMBIGUOUS IN SOURCE - resolve manually'
        WHEN TargetMatchCount = 0 THEN 'MISSING IN TARGET - has the new app been published here?'
        WHEN TargetMatchCount > 1 THEN 'AMBIGUOUS IN TARGET - resolve manually'
        ELSE 'OK'
    END AS Status
FROM #Resolution
ORDER BY (CASE WHEN SourceMatchCount = 1 AND TargetMatchCount = 1 THEN 1 ELSE 0 END), ObjectName;

DECLARE @UnresolvedCount INT = (SELECT COUNT(*) FROM #Resolution WHERE SourceMatchCount <> 1 OR TargetMatchCount <> 1);
PRINT N'Tables cleanly resolved: ' + CAST((SELECT COUNT(*) FROM #Resolution WHERE SourceMatchCount = 1 AND TargetMatchCount = 1) AS NVARCHAR(10)) + N' of ' + CAST((SELECT COUNT(*) FROM #Resolution) AS NVARCHAR(10));
IF @UnresolvedCount > 0
    PRINT N'*** ' + CAST(@UnresolvedCount AS NVARCHAR(10)) + N' table(s) NOT cleanly resolved - fix these before copying. See Status column above. ***';

-------------------------------------------------------------------------------
-- 6) COPY: only reaches here meaningfully once every row above is 'OK'.
--    For each cleanly-resolved pair: matches columns by name (excludes
--    rowversion/timestamp columns, which SQL Server generates automatically
--    and will reject any explicit value for), wraps IDENTITY columns with
--    SET IDENTITY_INSERT so original key values are preserved, and copies
--    all rows. Nothing here executes unless @DryRun = 0.
-------------------------------------------------------------------------------
IF OBJECT_ID('tempdb..#CopyLog') IS NOT NULL DROP TABLE #CopyLog;
CREATE TABLE #CopyLog (
    ObjectName NVARCHAR(250),
    OldTableId INT,
    NewTableId INT,
    RowsInSource INT NULL,
    RowsInTargetBefore INT NULL,
    RowsInTargetAfter INT NULL,
    ErrorText NVARCHAR(MAX) NULL
);

DECLARE @RowNo INT, @ObjectName NVARCHAR(250), @OldTableId INT, @NewTableId INT;
DECLARE @Src NVARCHAR(300), @Tgt NVARCHAR(300);
DECLARE @Cols NVARCHAR(MAX), @HasIdentity BIT, @CopySql NVARCHAR(MAX);
DECLARE @RowsSrc INT, @RowsTgtBefore INT, @RowsTgtAfter INT;

DECLARE tblcur CURSOR LOCAL FAST_FORWARD FOR
    SELECT RowNo, ObjectName, OldTableId, NewTableId, SourcePhysicalName, TargetPhysicalName
    FROM #Resolution
    WHERE SourceMatchCount = 1 AND TargetMatchCount = 1;

OPEN tblcur;
FETCH NEXT FROM tblcur INTO @RowNo, @ObjectName, @OldTableId, @NewTableId, @Src, @Tgt;

WHILE @@FETCH_STATUS = 0
BEGIN
    BEGIN TRY
        -- Column list common to both tables, excluding rowversion/timestamp
        -- (SQL Server auto-generates these; an explicit value is rejected)
        SET @Cols = NULL;
        SET @Sql = N'
            SELECT @ColsOut = STRING_AGG(QUOTENAME(sc.name), N'', '')
            FROM ' + QUOTENAME(@SourceDB) + N'.sys.columns sc
            JOIN sys.columns tc
                ON tc.name = sc.name
                AND tc.object_id = OBJECT_ID(N''' + REPLACE(@Tgt, N'''', N'''''') + N''')
            WHERE sc.object_id = OBJECT_ID(N''' + QUOTENAME(@SourceDB) + N'.' + REPLACE(@Src, N'''', N'''''') + N''')
              AND sc.is_computed = 0
              AND TYPE_NAME(sc.system_type_id) NOT IN (N''timestamp'', N''rowversion'');';
        EXEC sp_executesql @Sql, N'@ColsOut NVARCHAR(MAX) OUTPUT', @ColsOut = @Cols OUTPUT;

        -- Does the target table have an IDENTITY column that needs explicit preservation?
        SET @Sql = N'SELECT @HasIdOut = CASE WHEN EXISTS (
            SELECT 1 FROM sys.identity_columns WHERE object_id = OBJECT_ID(N''' + REPLACE(@Tgt, N'''', N'''''') + N''')
        ) THEN 1 ELSE 0 END;';
        EXEC sp_executesql @Sql, N'@HasIdOut BIT OUTPUT', @HasIdOut = @HasIdentity OUTPUT;

        -- Row counts before copy, for the verification report
        SET @Sql = N'SELECT @N = COUNT(*) FROM ' + QUOTENAME(@SourceDB) + N'.' + @Src + N';';
        EXEC sp_executesql @Sql, N'@N INT OUTPUT', @N = @RowsSrc OUTPUT;
        SET @Sql = N'SELECT @N = COUNT(*) FROM ' + @Tgt + N';';
        EXEC sp_executesql @Sql, N'@N INT OUTPUT', @N = @RowsTgtBefore OUTPUT;

        IF @DryRun = 1
        BEGIN
            PRINT N'[DRY RUN] Would copy ' + @ObjectName + N': ' + @Src + N' (' + CAST(@RowsSrc AS NVARCHAR(10)) + N' rows) -> ' + @Tgt
                + CASE WHEN @HasIdentity = 1 THEN N' [IDENTITY_INSERT]' ELSE N'' END;
            SET @RowsTgtAfter = @RowsTgtBefore;
        END
        ELSE
        BEGIN
            IF @RowsTgtBefore > 0
            BEGIN
                PRINT N'SKIPPED (target already has ' + CAST(@RowsTgtBefore AS NVARCHAR(10)) + N' rows - not re-copying): ' + @ObjectName;
                SET @RowsTgtAfter = @RowsTgtBefore;
            END
            ELSE
            BEGIN
                SET @CopySql = N'';
                IF @HasIdentity = 1
                    SET @CopySql = @CopySql + N'SET IDENTITY_INSERT ' + @Tgt + N' ON;' + CHAR(13);

                SET @CopySql = @CopySql + N'INSERT INTO ' + @Tgt + N' (' + @Cols + N') '
                    + N'SELECT ' + @Cols + N' FROM ' + QUOTENAME(@SourceDB) + N'.' + @Src + N';';

                IF @HasIdentity = 1
                    SET @CopySql = @CopySql + CHAR(13) + N'SET IDENTITY_INSERT ' + @Tgt + N' OFF;';

                EXEC sp_executesql @CopySql;

                SET @Sql = N'SELECT @N = COUNT(*) FROM ' + @Tgt + N';';
                EXEC sp_executesql @Sql, N'@N INT OUTPUT', @N = @RowsTgtAfter OUTPUT;

                PRINT N'Copied ' + @ObjectName + N': ' + CAST(@RowsSrc AS NVARCHAR(10)) + N' -> ' + CAST(@RowsTgtAfter AS NVARCHAR(10)) + N' rows';
            END
        END

        INSERT INTO #CopyLog (ObjectName, OldTableId, NewTableId, RowsInSource, RowsInTargetBefore, RowsInTargetAfter)
        VALUES (@ObjectName, @OldTableId, @NewTableId, @RowsSrc, @RowsTgtBefore, @RowsTgtAfter);
    END TRY
    BEGIN CATCH
        PRINT N'*** FAILED: ' + @ObjectName + N' - ' + ERROR_MESSAGE();
        INSERT INTO #CopyLog (ObjectName, OldTableId, NewTableId, ErrorText)
        VALUES (@ObjectName, @OldTableId, @NewTableId, ERROR_MESSAGE());
    END CATCH

    FETCH NEXT FROM tblcur INTO @RowNo, @ObjectName, @OldTableId, @NewTableId, @Src, @Tgt;
END

CLOSE tblcur;
DEALLOCATE tblcur;

-------------------------------------------------------------------------------
-- 7) Final verification report - row counts must match, ErrorText must be
--    NULL for every table. This is your evidence the migration is complete.
-------------------------------------------------------------------------------
SELECT
    ObjectName, OldTableId, NewTableId,
    RowsInSource, RowsInTargetBefore, RowsInTargetAfter,
    CASE WHEN ErrorText IS NOT NULL THEN N'ERROR'
         WHEN RowsInSource = RowsInTargetAfter THEN N'OK'
         ELSE N'MISMATCH - INVESTIGATE' END AS Status,
    ErrorText
FROM #CopyLog
ORDER BY (CASE WHEN ErrorText IS NOT NULL OR RowsInSource <> RowsInTargetAfter THEN 0 ELSE 1 END), ObjectName;
