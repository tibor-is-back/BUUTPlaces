enum PlacesListViewState: Equatable {
    case loading
    case loaded([PlacesListItemViewData])
    case empty
    case error(String)
}
