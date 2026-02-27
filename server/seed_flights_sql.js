const { getPool } = require('./sql_config');

const flights = [
  {
    airline: 'Vietnam Airlines',
    flightNumber: 'VN210',
    origin: 'Hà Nội',
    destination: 'Đà Nẵng',
    departureTime: '2025-11-18T06:00:00',
    arrivalTime: '2025-11-18T07:20:00',
    duration: '1h 20m',
    price: 1500000,
    availableSeats: 45,
    class: 'Economy',
    aircraftType: 'A321',
  },
  {
    airline: 'Vietnam Airlines',
    flightNumber: 'VN211',
    origin: 'Đà Nẵng',
    destination: 'Hà Nội',
    departureTime: '2025-11-18T18:30:00',
    arrivalTime: '2025-11-18T19:50:00',
    duration: '1h 20m',
    price: 1500000,
    availableSeats: 38,
    class: 'Economy',
    aircraftType: 'A321',
  },
  {
    airline: 'VietJet Air',
    flightNumber: 'VJ476',
    origin: 'Hà Nội',
    destination: 'Đà Nẵng',
    departureTime: '2025-11-18T08:45:00',
    arrivalTime: '2025-11-18T10:05:00',
    duration: '1h 20m',
    price: 1200000,
    availableSeats: 52,
    class: 'Economy',
    aircraftType: 'A320',
  },
  {
    airline: 'Bamboo Airways',
    flightNumber: 'QH1123',
    origin: 'Hà Nội',
    destination: 'Đà Nẵng',
    departureTime: '2025-11-18T10:30:00',
    arrivalTime: '2025-11-18T11:50:00',
    duration: '1h 20m',
    price: 1400000,
    availableSeats: 40,
    class: 'Economy',
    aircraftType: 'A320neo',
  },
  {
    airline: 'Bamboo Airways',
    flightNumber: 'QH1124',
    origin: 'Đà Nẵng',
    destination: 'Hà Nội',
    departureTime: '2025-11-18T15:00:00',
    arrivalTime: '2025-11-18T16:20:00',
    duration: '1h 20m',
    price: 1400000,
    availableSeats: 35,
    class: 'Economy',
    aircraftType: 'A320neo',
  },
  {
    airline: 'Vietnam Airlines',
    flightNumber: 'VN220',
    origin: 'Hà Nội',
    destination: 'TP Hồ Chí Minh',
    departureTime: '2025-11-18T07:00:00',
    arrivalTime: '2025-11-18T09:10:00',
    duration: '2h 10m',
    price: 2200000,
    availableSeats: 60,
    class: 'Economy',
    aircraftType: 'A350',
  },
  {
    airline: 'VietJet Air',
    flightNumber: 'VJ156',
    origin: 'Đà Nẵng',
    destination: 'TP Hồ Chí Minh',
    departureTime: '2025-11-18T09:30:00',
    arrivalTime: '2025-11-18T11:00:00',
    duration: '1h 30m',
    price: 1800000,
    availableSeats: 48,
    class: 'Economy',
    aircraftType: 'A321',
  },
  {
    airline: 'Vietnam Airlines',
    flightNumber: 'VN230',
    origin: 'Hà Nội',
    destination: 'TP Hồ Chí Minh',
    departureTime: '2025-11-18T14:00:00',
    arrivalTime: '2025-11-18T16:10:00',
    duration: '2h 10m',
    price: 2200000,
    availableSeats: 55,
    class: 'Economy',
    aircraftType: 'A350',
  },
];

async function seedFlights() {
  try {
    const pool = await getPool();
    
    console.log('Clearing existing flights...');
    await pool.request().query('DELETE FROM Flights');
    
    console.log('Seeding flights...');
    for (const flight of flights) {
      const flightId = `flight_${flight.flightNumber}_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
      
      await pool.request()
        .input('id', flightId)
        .input('airline', flight.airline)
        .input('flightNumber', flight.flightNumber)
        .input('origin', flight.origin)
        .input('destination', flight.destination)
        .input('departureTime', flight.departureTime)
        .input('arrivalTime', flight.arrivalTime)
        .input('duration', flight.duration)
        .input('price', flight.price)
        .input('availableSeats', flight.availableSeats)
        .input('class', flight.class)
        .input('aircraftType', flight.aircraftType)
        .input('createdAt', new Date())
        .query(`
          INSERT INTO Flights (
            id, airline, flightNumber, origin, destination,
            departureTime, arrivalTime, duration, price,
            availableSeats, class, aircraftType, createdAt
          ) VALUES (
            @id, @airline, @flightNumber, @origin, @destination,
            @departureTime, @arrivalTime, @duration, @price,
            @availableSeats, @class, @aircraftType, @createdAt
          )
        `);
      
      console.log(`✓ Seeded ${flight.flightNumber}: ${flight.origin} → ${flight.destination}`);
    }
    
    console.log('\n✅ Flights seeded successfully!');
    console.log(`Total flights: ${flights.length}`);
    
    process.exit(0);
  } catch (error) {
    console.error('❌ Error seeding flights:', error);
    process.exit(1);
  }
}

seedFlights();
