// StopwatchTests.cpp
// -------------------------------------------------------------------------
// Unit tests for StopwatchModel and StopwatchController, using the
// Qt Test framework.
//
// Each test exercises a single behaviour and uses QSignalSpy to assert
// that the expected signals are emitted. Test timing tolerances are
// loose on purpose to avoid CI flakes.
// -------------------------------------------------------------------------

#include <QtTest>
#include <QSignalSpy>
#include <QCoreApplication>

#include "models/stopwatchmodel.h"
#include "controllers/stopwatchcontroller.h"

class StopwatchTests : public QObject
{
    Q_OBJECT

private slots:
    // StopwatchModel
    void testStart_startsRunningAndEmitsSignals();
    void testStop_stopsRunningAndPreservesElapsed();
    void testReset_zeroesElapsedAndStops();
    void testElapsedTime_increasesWhileRunning();
    void testRunningState_transitionsCorrectly();

    // StopwatchController
    void testController_initialState();
    void testController_formatString();
    void testController_invokablesForwardToModel();
};

using ModelPtr  = std::unique_ptr<StopwatchModel>;
using CtlPtr    = std::unique_ptr<StopwatchController>;

// -------------------------------------------------------------------------
// StopwatchModel tests
// -------------------------------------------------------------------------

void StopwatchTests::testStart_startsRunningAndEmitsSignals()
{
    ModelPtr m(new StopwatchModel);
    QSignalSpy runningSpy(m.get(), &StopwatchModel::runningStateChanged);
    QSignalSpy elapsedSpy (m.get(), &StopwatchModel::elapsedTimeChanged);

    m->start();

    QVERIFY(m->isRunning());
    QCOMPARE(runningSpy.count(), 1);
    QVERIFY (elapsedSpy.count()  >= 1);
}

void StopwatchTests::testStop_stopsRunningAndPreservesElapsed()
{
    ModelPtr m(new StopwatchModel);
    m->start();
    // Let some time elapse.
    QTest::qWait(60);
    m->stop();

    QVERIFY(!m->isRunning());
    const qint64 t1 = m->elapsedMilliseconds();
    QVERIFY(t1 > 0);

    // After stopping, elapsed time must not grow.
    QTest::qWait(40);
    const qint64 t2 = m->elapsedMilliseconds();
    QCOMPARE(t1, t2);
}

void StopwatchTests::testReset_zeroesElapsedAndStops()
{
    ModelPtr m(new StopwatchModel);
    m->start();
    QTest::qWait(40);
    m->reset();

    QVERIFY(!m->isRunning());
    QCOMPARE(m->elapsedMilliseconds(), 0);
}

void StopwatchTests::testElapsedTime_increasesWhileRunning()
{
    ModelPtr m(new StopwatchModel);
    m->start();
    const qint64 t0 = m->elapsedMilliseconds();
    QVERIFY(t0 >= 0);

    QTest::qWait(80);
    const qint64 t1 = m->elapsedMilliseconds();
    QVERIFY(t1 > t0);

    m->stop();
    const qint64 t2 = m->elapsedMilliseconds();
    QVERIFY(t2 >= t1);
}

void StopwatchTests::testRunningState_transitionsCorrectly()
{
    ModelPtr m(new StopwatchModel);
    QSignalSpy spy(m.get(), &StopwatchModel::runningStateChanged);

    QVERIFY(!m->isRunning());

    m->start();
    QVERIFY(m->isRunning());
    QCOMPARE(spy.count(), 1);

    // Calling start again should not re-emit.
    m->start();
    QCOMPARE(spy.count(), 1);

    m->stop();
    QVERIFY(!m->isRunning());
    QCOMPARE(spy.count(), 2);

    // Calling stop when already stopped should not re-emit.
    m->stop();
    QCOMPARE(spy.count(), 2);

    m->reset();
    QVERIFY(!m->isRunning());
    QCOMPARE(spy.count(), 3);
}

// -------------------------------------------------------------------------
// StopwatchController tests
// -------------------------------------------------------------------------

void StopwatchTests::testController_initialState()
{
    ModelPtr  m(new StopwatchModel);
    CtlPtr    c(new StopwatchController(m.get()));

    QCOMPARE(c->running(), false);
    QCOMPARE(c->elapsedMs(), 0);
    QCOMPARE(c->timeString(), QStringLiteral("00:00:00.000"));
}

void StopwatchTests::testController_formatString()
{
    ModelPtr m(new StopwatchModel);
    CtlPtr   c(new StopwatchController(m.get()));

    m->start();
    QTest::qWait(15);
    m->stop();

    const QString s = c->timeString();
    // Format must be exactly HH:MM:SS.mmm (12 chars including the dot).
    QCOMPARE(s.size(), 12);
    QVERIFY(s[2]  == QLatin1Char(':'));
    QVERIFY(s[5]  == QLatin1Char(':'));
    QVERIFY(s[8]  == QLatin1Char('.'));
}

void StopwatchTests::testController_invokablesForwardToModel()
{
    ModelPtr m(new StopwatchModel);
    CtlPtr   c(new StopwatchController(m.get()));

    QSignalSpy runningSpy(c.get(), &StopwatchController::runningChanged);
    QSignalSpy timeSpy   (c.get(), &StopwatchController::timeChanged);

    c->start();
    QVERIFY(c->running());
    QVERIFY(m->isRunning());
    QVERIFY(runningSpy.count() >= 1);

    QTest::qWait(40);
    c->stop();
    QVERIFY(!c->running());
    QVERIFY(!m->isRunning());

    c->reset();
    QCOMPARE(c->elapsedMs(), 0);
    QVERIFY(timeSpy.count() >= 1);
}

QTEST_MAIN(StopwatchTests)
#include "StopwatchTests.moc"
