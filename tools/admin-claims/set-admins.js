// gives or removes the "admin" custom claim on accounts, by their email
// run it when you have to update it
const { initializeApp, applicationDefault } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');

// emails come from admins.json, not committed to git
let lists;
try {
  lists = require('./admins.json');
} catch (err) {
  if (err.code === 'MODULE_NOT_FOUND') {
    console.error('Missing admins.json. Copy admins.example.json to admins.json and fill in the emails.');
  } else {
    console.error('admins.json could not be read. Check that it is valid JSON (quotes, commas, no trailing comma):', err.message);
  }
  process.exit(1);
}
const ADMIN_EMAILS = lists.admins || [];
const REVOKE_EMAILS = lists.revoke || [];

initializeApp({
    // reads GOOGLE_APPLICATION_CREDENTIALS
    credential: applicationDefault(),
    projectId: 'conwayartwalk',
});
const auth = getAuth();

const clean = (email) => email.trim().toLowerCase();

async function setClaim(email, claims) {
    try {
        const user = await auth.getUserByEmail(clean(email));
        await auth.setCustomUserClaims(user.uid, claims);
        console.log(`${claims ? 'admin set    ' : 'admin removed'}: ${email}`);
    } catch (err) {
        console.log(`skipped ${email}: ${err.code || err.message}`);
    }
}

async function listAdmins() {
    console.log('\nCurrent admins:');
    let pageToken;
    let count = 0;
    do {
        const page = await auth.listUsers(1000, pageToken);
        for (const user of page.users) {
            if (user.customClaims && user.customClaims.admin === true) {
                console.log(`  ${user.email}  (${user.uid})`);
                count++;
            }
        }
    pageToken = page.pageToken;
    } while (pageToken);
        if (count === 0) console.log('  (none)');
}

async function main() {
    for (const email of ADMIN_EMAILS) await setClaim(email, { admin: true });
    for (const email of REVOKE_EMAILS) await setClaim(email, null);
    await listAdmins();
}

main().catch((err) => {
console.error(err);
process.exit(1);
});