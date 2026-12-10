from v2.scrapers.base import BaseScraper


class PlayersScraper(BaseScraper):
    # baseball-reference renamed #team_batting to #players_standard_batting.
    # Column layout also shifted: name is now td[0], position is td[2].
    #
    # A pitcher with zero plate appearances that season (every AL pitcher
    # pre-2022, every pitcher post-2022 universal DH) never shows up in the
    # batting table, so the pitching table has to be scraped too -- otherwise
    # those players are never synced, full stop, no matter how many times the
    # roster is re-crawled.
    def parse_data(self):
        batting = self._parse_table("#players_standard_batting")
        pitching = self._parse_table("#players_standard_pitching")
        return {"players": self._merge(batting, pitching)}

    def _parse_table(self, selector):
        return [self._parse_player(row) for row in self.table_rows(selector)]

    def _parse_player(self, row):
        name_cell = row[0]
        return {
            "name": name_cell.find_element("a").text,
            "abbr": name_cell.get_attribute("data-append-csv"),
            "position": row[2].text,
        }

    # Two-way players appear in both tables; keep the batting table's entry
    # (and position) for them since it's listed first.
    def _merge(self, batting, pitching):
        seen = {player["abbr"] for player in batting}
        return batting + [player for player in pitching if player["abbr"] not in seen]
