const functions = require("firebase-functions");
const admin = require("firebase-admin");
admin.initializeApp();
const db = admin.firestore();

// Gira ogni giorno a mezzanotte
exports.generateDailySlots = functions.pubsub.schedule('0 0 * * *').timeZone('Europe/Rome').onRun(async (context) => {
    const barbersSnapshot = await db.collection('barbers').get();
    
    // Calcoliamo la data tra 30 giorni
    const targetDate = new Date();
    targetDate.setDate(targetDate.getDate() + 30);
    const dateString = targetDate.toISOString().split('T')[0]; // "YYYY-MM-DD"
    const dayOfWeek = targetDate.toLocaleLowerCase('en-US', { weekday: 'long' }); // es. "monday"

    const batch = db.batch();

    barbersSnapshot.forEach((barberDoc) => {
        const barberData = barberDoc.data();
        const workingHours = barberData.workingHours[dayOfWeek];

        // Se è chiuso o è in ferie, non genera slot
        if (!workingHours || barberData.holidays.includes(dateString)) return;

        // Logica semplificata: Genera slot ogni 30 min dalle "open" alle "close"
        let currentHour = parseInt(workingHours.open.split(':')[0]);
        let currentMin = parseInt(workingHours.open.split(':')[1]);
        const closeHour = parseInt(workingHours.close.split(':')[0]);

        while (currentHour < closeHour) {
            const startTimeStr = `${currentHour.toString().padStart(2, '0')}:${currentMin.toString().padStart(2, '0')}`;
            
            // Incrementa di 30 min
            currentMin += 30;
            if (currentMin >= 60) {
                currentMin = 0;
                currentHour += 1;
            }
            const endTimeStr = `${currentHour.toString().padStart(2, '0')}:${currentMin.toString().padStart(2, '0')}`;

            const slotRef = db.collection('slots').doc(barberDoc.id).collection(dateString).doc(startTimeStr);
            
            batch.set(slotRef, {
                startTime: startTimeStr,
                endTime: endTimeStr,
                status: 'available',
                bookingId: null
            });
        }
    });

    await batch.commit();
    console.log(`Slot generati con successo per il ${dateString}`);
    return null;
});