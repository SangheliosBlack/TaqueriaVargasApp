class CoolDataTableState {
  final int showQuantity;
  final int currentPage;
  final int? sortColumnIndex;
  final bool sortAscending;
  final String searchText;

  const CoolDataTableState(
      {this.showQuantity = 0,
      this.currentPage = 1,
      this.sortColumnIndex,
      this.sortAscending = true,
      this.searchText = ''});

  CoolDataTableState copyWith(
      {int? showQuantity,
      int? currentPage,
      int? sortColumnIndex,
      bool? sortAscending,
      String? searchText}) {
    return CoolDataTableState(
      showQuantity: showQuantity ?? this.showQuantity,
      currentPage: currentPage ?? this.currentPage,
      sortColumnIndex: sortColumnIndex ?? this.sortColumnIndex,
      sortAscending: sortAscending ?? this.sortAscending,
      searchText: searchText ?? this.searchText,
    );
  }
}
