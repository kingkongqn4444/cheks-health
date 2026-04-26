import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

async function main() {
  // Seed metric thresholds
  const thresholds = [
    // Blood Pressure - Systolic
    {
      metricType: 'blood_pressure',
      unit: 'mmHg',
      field: 'systolic',
      goodMin: 90, goodMax: 120,
      warningMin: 120, warningMax: 140,
      dangerMin: 140, dangerMax: 200,
      descriptionVi: 'Huyết áp tâm thu',
    },
    // Blood Pressure - Diastolic
    {
      metricType: 'blood_pressure',
      unit: 'mmHg',
      field: 'diastolic',
      goodMin: 60, goodMax: 80,
      warningMin: 80, warningMax: 90,
      dangerMin: 90, dangerMax: 130,
      descriptionVi: 'Huyết áp tâm trương',
    },
    // Heart Rate
    {
      metricType: 'heart_rate',
      unit: 'bpm',
      field: 'value',
      goodMin: 60, goodMax: 100,
      warningMin: 50, warningMax: 110,
      dangerMin: 40, dangerMax: 150,
      descriptionVi: 'Nhịp tim',
    },
    // Blood Glucose (fasting)
    {
      metricType: 'blood_glucose',
      unit: 'mg/dL',
      field: 'value',
      goodMin: 70, goodMax: 100,
      warningMin: 100, warningMax: 125,
      dangerMin: 126, dangerMax: 400,
      descriptionVi: 'Đường huyết (lúc đói)',
    },
    // BMI
    {
      metricType: 'bmi',
      unit: 'kg/m²',
      field: 'value',
      goodMin: 18.5, goodMax: 24.9,
      warningMin: 25, warningMax: 29.9,
      dangerMin: 30, dangerMax: 50,
      descriptionVi: 'Chỉ số khối cơ thể',
    },
    // Cholesterol (Total)
    {
      metricType: 'cholesterol',
      unit: 'mg/dL',
      field: 'value',
      goodMin: 0, goodMax: 200,
      warningMin: 200, warningMax: 239,
      dangerMin: 240, dangerMax: 500,
      descriptionVi: 'Cholesterol toàn phần',
    },
    // Temperature
    {
      metricType: 'temperature',
      unit: '°C',
      field: 'value',
      goodMin: 36.1, goodMax: 37.2,
      warningMin: 37.3, warningMax: 38.0,
      dangerMin: 38.1, dangerMax: 42.0,
      descriptionVi: 'Nhiệt độ cơ thể',
    },
  ];

  for (const threshold of thresholds) {
    await prisma.metricThreshold.upsert({
      where: {
        metricType_field: {
          metricType: threshold.metricType,
          field: threshold.field,
        },
      },
      update: threshold,
      create: threshold,
    });
  }

  console.log(`Seeded ${thresholds.length} metric thresholds`);
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
