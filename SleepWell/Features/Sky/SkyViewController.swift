import UIKit

/// "My Night Sky": every tracked night of the week or month as a sky object.
final class SkyViewController: UIViewController {

    private enum Segue {
        static let night = "showNight"
        static let shop = "showShop"
    }

    private enum Layout {
        static let columns: CGFloat = 3
        static let spacing: CGFloat = 12
        static let heightRatio: CGFloat = 1.35
    }

    @IBOutlet private weak var rangeControl: UISegmentedControl!
    @IBOutlet private weak var periodLabel: UILabel!
    @IBOutlet private weak var collectionView: UICollectionView!
    @IBOutlet private weak var nightsLabel: UILabel!
    @IBOutlet private weak var brightLabel: UILabel!
    @IBOutlet private weak var coinsLabel: UILabel!
    @IBOutlet private weak var stateView: StateView!

    private let skyService = SkyService()
    private var nights: [SleepSession] = []
    private var range: SkyRange = .week

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        for (index, range) in SkyRange.allCases.enumerated() {
            rangeControl.setTitle(range.title, forSegmentAt: index)
        }
        stateView.onRetry = { [weak self] in
            self?.loadSky()
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Reload every time: a night may have just been tracked on the Tracker tab.
        loadSky()
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        switch segue.identifier {
        case Segue.night:
            guard
                let destination = segue.destination as? SkyNightDetailViewController,
                let cell = sender as? UICollectionViewCell,
                let indexPath = collectionView.indexPath(for: cell)
            else { return }
            destination.night = nights[indexPath.item]
        case Segue.shop:
            guard let destination = segue.destination as? ShopViewController else { return }
            // Data coming back: the shop tells us when the active item or balance changed.
            destination.onCatalogChanged = { [weak self] _ in
                self?.loadSky()
            }
        default:
            break
        }
    }

    // MARK: - Actions

    @IBAction private func rangeChanged(_ sender: UISegmentedControl) {
        range = SkyRange.allCases[sender.selectedSegmentIndex]
        loadSky()
    }

    // MARK: - Private

    private func loadSky() {
        if nights.isEmpty {
            stateView.render(ViewState<SkyResponse>.loading)
        }
        skyService.fetchSky(range: range) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let sky):
                self.show(sky)
            case .failure(let error):
                self.nights = []
                self.collectionView.reloadData()
                self.stateView.render(ViewState<SkyResponse>.error(error.message))
            }
        }
    }

    private func show(_ sky: SkyResponse) {
        nights = sky.nights
        collectionView.reloadData()
        periodLabel.text = sky.periodText
        nightsLabel.text = String(sky.stats.nights)
        brightLabel.text = String(sky.stats.bright)
        coinsLabel.text = sky.stats.coinsEarned.formatted()

        let state: ViewState<SkyResponse> = sky.nights.isEmpty
            ? .empty("No nights this \(range.rawValue) yet.\nTrack tonight to grow your sky.")
            : .loaded(sky)
        stateView.render(state)
    }
}

// MARK: - UICollectionViewDataSource

extension SkyViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        nights.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(
            withReuseIdentifier: SkyNightCell.reuseIdentifier,
            for: indexPath
        ) as! SkyNightCell
        cell.configure(with: nights[indexPath.item])
        return cell
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension SkyViewController: UICollectionViewDelegateFlowLayout {
    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let totalSpacing = Layout.spacing * (Layout.columns - 1)
        let width = floor((collectionView.bounds.width - totalSpacing) / Layout.columns)
        return CGSize(width: width, height: floor(width * Layout.heightRatio))
    }
}
